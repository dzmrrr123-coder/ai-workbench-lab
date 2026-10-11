package errors

import (
	stderrors "errors"
	"fmt"
)

var (
	ErrNotFound      = stderrors.New("resource not found")
	ErrAlreadyExists = stderrors.New("resource already exists")
	ErrInvalidInput  = stderrors.New("invalid input")
	ErrUnauthorized  = stderrors.New("unauthorized")
	ErrForbidden     = stderrors.New("forbidden")
	ErrInternal      = stderrors.New("internal server error")
	ErrDatabase      = stderrors.New("database error")
	ErrMigration     = stderrors.New("migration error")
)

type AppError struct {
	Code    string
	Message string
	Err     error
}

func (e *AppError) Error() string {
	if e.Err != nil {
		return fmt.Sprintf("%s: %v", e.Message, e.Err)
	}
	return e.Message
}

func (e *AppError) Unwrap() error {
	return e.Err
}

func NewAppError(code, message string, err error) *AppError {
	return &AppError{
		Code:    code,
		Message: message,
		Err:     err,
	}
}

func Wrap(err error, code, message string) *AppError {
	return &AppError{
		Code:    code,
		Message: message,
		Err:     err,
	}
}

// Is reports whether err matches target, unwrapping through AppError and
// %w chains. Without this, callers must import the stdlib "errors" package
// under an alias alongside this one.
func Is(err, target error) bool { return stderrors.Is(err, target) }

// As finds the first error in err's chain matching target.
func As(err error, target any) bool { return stderrors.As(err, target) }

func IsNotFound(err error) bool {
	return stderrors.Is(err, ErrNotFound)
}

func IsAlreadyExists(err error) bool {
	return stderrors.Is(err, ErrAlreadyExists)
}

func IsInvalidInput(err error) bool {
	return stderrors.Is(err, ErrInvalidInput)
}
