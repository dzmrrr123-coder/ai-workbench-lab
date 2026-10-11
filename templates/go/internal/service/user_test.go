package service

import (
	"context"
	"testing"

	"github.com/google/uuid"
	"github.com/yourorg/go-template/internal/repository"
	"github.com/yourorg/go-template/pkg/errors"
)

// stubRepo implements repository.UserRepository in memory so the service
// layer can be tested without a live PostgreSQL.
type stubRepo struct {
	users     map[uuid.UUID]*repository.User
	byEmail   map[string]uuid.UUID
	createErr error
}

func newStub() *stubRepo {
	return &stubRepo{
		users:   map[uuid.UUID]*repository.User{},
		byEmail: map[string]uuid.UUID{},
	}
}

func (s *stubRepo) Create(_ context.Context, u *repository.User) error {
	if s.createErr != nil {
		return s.createErr
	}
	if _, exists := s.byEmail[u.Email]; exists {
		return errors.ErrAlreadyExists
	}
	u.ID = uuid.New()
	s.users[u.ID] = u
	s.byEmail[u.Email] = u.ID
	return nil
}

func (s *stubRepo) GetByID(_ context.Context, id uuid.UUID) (*repository.User, error) {
	u, ok := s.users[id]
	if !ok {
		return nil, errors.ErrNotFound
	}
	return u, nil
}

func (s *stubRepo) GetByEmail(_ context.Context, email string) (*repository.User, error) {
	id, ok := s.byEmail[email]
	if !ok {
		return nil, errors.ErrNotFound
	}
	return s.users[id], nil
}

func (s *stubRepo) List(_ context.Context, _, _ int) ([]*repository.User, error) {
	out := make([]*repository.User, 0, len(s.users))
	for _, u := range s.users {
		out = append(out, u)
	}
	return out, nil
}

func (s *stubRepo) Update(_ context.Context, u *repository.User) error {
	if _, ok := s.users[u.ID]; !ok {
		return errors.ErrNotFound
	}
	s.users[u.ID] = u
	return nil
}

func (s *stubRepo) Delete(_ context.Context, id uuid.UUID) error {
	if _, ok := s.users[id]; !ok {
		return errors.ErrNotFound
	}
	delete(s.users, id)
	return nil
}

func TestCreateUser_HappyPath(t *testing.T) {
	svc := NewUserService(newStub())

	got, err := svc.CreateUser(context.Background(), "a@example.com", "Ada")
	if err != nil {
		t.Fatalf("CreateUser: %v", err)
	}
	if got.Email != "a@example.com" || got.Name != "Ada" {
		t.Fatalf("unexpected user: %+v", got)
	}
	if got.ID == uuid.Nil {
		t.Fatal("expected an assigned ID")
	}
}

func TestCreateUser_RejectsBlankInput(t *testing.T) {
	svc := NewUserService(newStub())

	if _, err := svc.CreateUser(context.Background(), "", "Ada"); !errors.IsInvalidInput(err) {
		t.Fatalf("blank email: want ErrInvalidInput, got %v", err)
	}
	if _, err := svc.CreateUser(context.Background(), "a@example.com", ""); !errors.IsInvalidInput(err) {
		t.Fatalf("blank name: want ErrInvalidInput, got %v", err)
	}
}

func TestCreateUser_RejectsDuplicateEmail(t *testing.T) {
	svc := NewUserService(newStub())
	ctx := context.Background()

	if _, err := svc.CreateUser(ctx, "dup@example.com", "First"); err != nil {
		t.Fatalf("first create: %v", err)
	}
	if _, err := svc.CreateUser(ctx, "dup@example.com", "Second"); !errors.IsAlreadyExists(err) {
		t.Fatalf("want ErrAlreadyExists, got %v", err)
	}
}

func TestGetUser_NotFound(t *testing.T) {
	svc := NewUserService(newStub())

	if _, err := svc.GetUser(context.Background(), uuid.New()); !errors.IsNotFound(err) {
		t.Fatalf("want ErrNotFound, got %v", err)
	}
}

func TestUpdateUser_RejectsEmailOwnedByAnother(t *testing.T) {
	repo := newStub()
	svc := NewUserService(repo)
	ctx := context.Background()

	first, err := svc.CreateUser(ctx, "first@example.com", "First")
	if err != nil {
		t.Fatalf("seed first: %v", err)
	}
	if _, err := svc.CreateUser(ctx, "second@example.com", "Second"); err != nil {
		t.Fatalf("seed second: %v", err)
	}

	// second user tries to claim first's address
	if _, err := svc.UpdateUser(ctx, first.ID, "second@example.com", "First"); !errors.IsAlreadyExists(err) {
		t.Fatalf("want ErrAlreadyExists, got %v", err)
	}
}

func TestUpdateUser_KeepsOwnEmail(t *testing.T) {
	svc := NewUserService(newStub())
	ctx := context.Background()

	u, err := svc.CreateUser(ctx, "me@example.com", "Old")
	if err != nil {
		t.Fatalf("seed: %v", err)
	}

	// Updating with your own address is not a conflict.
	got, err := svc.UpdateUser(ctx, u.ID, "me@example.com", "New")
	if err != nil {
		t.Fatalf("UpdateUser: %v", err)
	}
	if got.Name != "New" {
		t.Fatalf("expected name New, got %q", got.Name)
	}
}

func TestDeleteUser_NotFound(t *testing.T) {
	svc := NewUserService(newStub())

	if err := svc.DeleteUser(context.Background(), uuid.New()); !errors.IsNotFound(err) {
		t.Fatalf("want ErrNotFound, got %v", err)
	}
}

func TestListUsers_ClampsPaging(t *testing.T) {
	repo := newStub()
	svc := NewUserService(repo)
	ctx := context.Background()

	for _, e := range []string{"a@x.com", "b@x.com"} {
		if _, err := svc.CreateUser(ctx, e, "N"); err != nil {
			t.Fatalf("seed %s: %v", e, err)
		}
	}

	// Absurd limit/offset must not panic or return nonsense.
	got, err := svc.ListUsers(ctx, 100000, -5)
	if err != nil {
		t.Fatalf("ListUsers: %v", err)
	}
	if len(got) != 2 {
		t.Fatalf("expected 2 users, got %d", len(got))
	}
}
