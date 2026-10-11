package service

import (
	"context"

	"github.com/google/uuid"
	"github.com/yourorg/go-template/internal/repository"
	"github.com/yourorg/go-template/pkg/errors"
)

type UserService interface {
	CreateUser(ctx context.Context, email, name string) (*repository.User, error)
	GetUser(ctx context.Context, id uuid.UUID) (*repository.User, error)
	GetUserByEmail(ctx context.Context, email string) (*repository.User, error)
	ListUsers(ctx context.Context, limit, offset int) ([]*repository.User, error)
	UpdateUser(ctx context.Context, id uuid.UUID, email, name string) (*repository.User, error)
	DeleteUser(ctx context.Context, id uuid.UUID) error
}

type userService struct {
	userRepo repository.UserRepository
}

func NewUserService(userRepo repository.UserRepository) UserService {
	return &userService{userRepo: userRepo}
}

func (s *userService) CreateUser(ctx context.Context, email, name string) (*repository.User, error) {
	if email == "" || name == "" {
		return nil, errors.NewAppError("INVALID_INPUT", "Email and name are required", errors.ErrInvalidInput)
	}

	// Check if email already exists
	existing, err := s.userRepo.GetByEmail(ctx, email)
	if err == nil && existing != nil {
		return nil, errors.NewAppError("EMAIL_EXISTS", "Email already registered", errors.ErrAlreadyExists)
	}

	user := &repository.User{
		Email: email,
		Name:  name,
	}

	if err := s.userRepo.Create(ctx, user); err != nil {
		return nil, errors.Wrap(err, "CREATE_USER", "Failed to create user")
	}

	return user, nil
}

func (s *userService) GetUser(ctx context.Context, id uuid.UUID) (*repository.User, error) {
	user, err := s.userRepo.GetByID(ctx, id)
	if err != nil {
		if errors.IsNotFound(err) {
			return nil, errors.NewAppError("USER_NOT_FOUND", "User not found", errors.ErrNotFound)
		}
		return nil, errors.Wrap(err, "GET_USER", "Failed to get user")
	}
	return user, nil
}

func (s *userService) GetUserByEmail(ctx context.Context, email string) (*repository.User, error) {
	user, err := s.userRepo.GetByEmail(ctx, email)
	if err != nil {
		if errors.IsNotFound(err) {
			return nil, errors.NewAppError("USER_NOT_FOUND", "User not found", errors.ErrNotFound)
		}
		return nil, errors.Wrap(err, "GET_USER_BY_EMAIL", "Failed to get user by email")
	}
	return user, nil
}

func (s *userService) ListUsers(ctx context.Context, limit, offset int) ([]*repository.User, error) {
	if limit <= 0 || limit > 100 {
		limit = 20
	}
	if offset < 0 {
		offset = 0
	}

	users, err := s.userRepo.List(ctx, limit, offset)
	if err != nil {
		return nil, errors.Wrap(err, "LIST_USERS", "Failed to list users")
	}
	return users, nil
}

func (s *userService) UpdateUser(ctx context.Context, id uuid.UUID, email, name string) (*repository.User, error) {
	if email == "" || name == "" {
		return nil, errors.NewAppError("INVALID_INPUT", "Email and name are required", errors.ErrInvalidInput)
	}

	user, err := s.userRepo.GetByID(ctx, id)
	if err != nil {
		if errors.IsNotFound(err) {
			return nil, errors.NewAppError("USER_NOT_FOUND", "User not found", errors.ErrNotFound)
		}
		return nil, errors.Wrap(err, "GET_USER_FOR_UPDATE", "Failed to get user for update")
	}

	// Check if email is taken by another user
	if user.Email != email {
		existing, err := s.userRepo.GetByEmail(ctx, email)
		if err == nil && existing != nil && existing.ID != id {
			return nil, errors.NewAppError("EMAIL_EXISTS", "Email already registered", errors.ErrAlreadyExists)
		}
	}

	user.Email = email
	user.Name = name

	if err := s.userRepo.Update(ctx, user); err != nil {
		return nil, errors.Wrap(err, "UPDATE_USER", "Failed to update user")
	}

	return user, nil
}

func (s *userService) DeleteUser(ctx context.Context, id uuid.UUID) error {
	_, err := s.userRepo.GetByID(ctx, id)
	if err != nil {
		if errors.IsNotFound(err) {
			return errors.NewAppError("USER_NOT_FOUND", "User not found", errors.ErrNotFound)
		}
		return errors.Wrap(err, "GET_USER_FOR_DELETE", "Failed to get user for delete")
	}

	if err := s.userRepo.Delete(ctx, id); err != nil {
		return errors.Wrap(err, "DELETE_USER", "Failed to delete user")
	}

	return nil
}
