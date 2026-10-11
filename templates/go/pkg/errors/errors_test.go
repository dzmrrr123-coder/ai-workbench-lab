package errors

import (
	stderrors "errors"
	"testing"
)

func TestSentinels_SurviveWrapping(t *testing.T) {
	wrapped := Wrap(ErrNotFound, "USER_NOT_FOUND", "human message")

	if !IsNotFound(wrapped) {
		t.Fatal("IsNotFound should see through Wrap")
	}

	var appErr *AppError
	if !stderrors.As(wrapped, &appErr) {
		t.Fatal("errors.As should recover the *AppError")
	}
	if appErr.Code != "USER_NOT_FOUND" {
		t.Fatalf("Code = %q, want USER_NOT_FOUND", appErr.Code)
	}
	if appErr.Unwrap() == nil {
		t.Fatal("Unwrap should return the cause")
	}
}

func TestSentinels_DoNotMatchUnrelatedCause(t *testing.T) {
	// An unrelated cause must NOT be reported as any sentinel, or every
	// handler would map real failures onto a plausible-looking status code.
	unrelated := Wrap(stderrors.New("disk on fire"), "X", "boom")

	if IsNotFound(unrelated) {
		t.Fatal("unrelated error must not read as NotFound")
	}
	if IsAlreadyExists(unrelated) {
		t.Fatal("unrelated error must not read as AlreadyExists")
	}
	if IsInvalidInput(unrelated) {
		t.Fatal("unrelated error must not read as InvalidInput")
	}
}

func TestSentinelChecks_AreSpecific(t *testing.T) {
	if IsAlreadyExists(ErrNotFound) {
		t.Fatal("ErrNotFound must not read as AlreadyExists")
	}
	if IsInvalidInput(ErrNotFound) {
		t.Fatal("ErrNotFound must not read as InvalidInput")
	}
	if !IsAlreadyExists(ErrAlreadyExists) {
		t.Fatal("ErrAlreadyExists should match itself")
	}
}

func TestAppError_MessageWithoutCause(t *testing.T) {
	e := NewAppError("CODE", "message only", nil)
	if e.Error() != "message only" {
		t.Fatalf("Error() = %q, want %q", e.Error(), "message only")
	}
}
