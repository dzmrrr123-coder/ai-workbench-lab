package handler

import (
	"encoding/json"
	stderrors "errors"
	"net/http"

	"github.com/go-chi/chi/v5"
	"github.com/google/uuid"
	"github.com/rs/zerolog/log"
	"github.com/yourorg/go-template/internal/service"
	"github.com/yourorg/go-template/pkg/errors"
)

type UserHandler struct {
	userService service.UserService
}

func NewUserHandler(userService service.UserService) *UserHandler {
	return &UserHandler{userService: userService}
}

type createUserRequest struct {
	Email string `json:"email"`
	Name  string `json:"name"`
}

type updateUserRequest struct {
	Email string `json:"email"`
	Name  string `json:"name"`
}

type errorResponse struct {
	Error   string `json:"error"`
	Code    string `json:"code,omitempty"`
	Message string `json:"message,omitempty"`
}

func (h *UserHandler) CreateUser(w http.ResponseWriter, r *http.Request) {
	var req createUserRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "Invalid request body", "INVALID_BODY", err.Error())
		return
	}

	user, err := h.userService.CreateUser(r.Context(), req.Email, req.Name)
	if err != nil {
		h.handleError(w, err)
		return
	}

	writeJSON(w, http.StatusCreated, user)
}

func (h *UserHandler) GetUser(w http.ResponseWriter, r *http.Request) {
	idStr := chi.URLParam(r, "id")
	id, err := uuid.Parse(idStr)
	if err != nil {
		writeError(w, http.StatusBadRequest, "Invalid user ID", "INVALID_ID", err.Error())
		return
	}

	user, err := h.userService.GetUser(r.Context(), id)
	if err != nil {
		h.handleError(w, err)
		return
	}

	writeJSON(w, http.StatusOK, user)
}

func (h *UserHandler) GetUserByEmail(w http.ResponseWriter, r *http.Request) {
	email := r.URL.Query().Get("email")
	if email == "" {
		writeError(w, http.StatusBadRequest, "Email query parameter required", "MISSING_EMAIL", "")
		return
	}

	user, err := h.userService.GetUserByEmail(r.Context(), email)
	if err != nil {
		h.handleError(w, err)
		return
	}

	writeJSON(w, http.StatusOK, user)
}

func (h *UserHandler) ListUsers(w http.ResponseWriter, r *http.Request) {
	limit := 20
	offset := 0
	// Parse query params if needed

	users, err := h.userService.ListUsers(r.Context(), limit, offset)
	if err != nil {
		h.handleError(w, err)
		return
	}

	writeJSON(w, http.StatusOK, users)
}

func (h *UserHandler) UpdateUser(w http.ResponseWriter, r *http.Request) {
	idStr := chi.URLParam(r, "id")
	id, err := uuid.Parse(idStr)
	if err != nil {
		writeError(w, http.StatusBadRequest, "Invalid user ID", "INVALID_ID", err.Error())
		return
	}

	var req updateUserRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "Invalid request body", "INVALID_BODY", err.Error())
		return
	}

	user, err := h.userService.UpdateUser(r.Context(), id, req.Email, req.Name)
	if err != nil {
		h.handleError(w, err)
		return
	}

	writeJSON(w, http.StatusOK, user)
}

func (h *UserHandler) DeleteUser(w http.ResponseWriter, r *http.Request) {
	idStr := chi.URLParam(r, "id")
	id, err := uuid.Parse(idStr)
	if err != nil {
		writeError(w, http.StatusBadRequest, "Invalid user ID", "INVALID_ID", err.Error())
		return
	}

	err = h.userService.DeleteUser(r.Context(), id)
	if err != nil {
		h.handleError(w, err)
		return
	}

	w.WriteHeader(http.StatusNoContent)
}

func (h *UserHandler) handleError(w http.ResponseWriter, err error) {
	var appErr *errors.AppError
	// stderrors is the stdlib package: pkg/errors does not expose As().
	if stderrors.As(err, &appErr) {
		switch appErr.Code {
		case "USER_NOT_FOUND":
			writeError(w, http.StatusNotFound, appErr.Message, appErr.Code, "")
		case "EMAIL_EXISTS":
			writeError(w, http.StatusConflict, appErr.Message, appErr.Code, "")
		case "INVALID_INPUT":
			writeError(w, http.StatusBadRequest, appErr.Message, appErr.Code, "")
		case "INTERNAL":
			writeError(w, http.StatusInternalServerError, "Internal server error", "INTERNAL", "")
		default:
			// Log the cause. A 500 with no log line is undiagnosable --
			// the client sees a generic message and the server shows nothing.
			log.Error().Err(err).Str("code", appErr.Code).Msg("unhandled application error")
			writeError(w, http.StatusInternalServerError, "Internal server error", "INTERNAL", "")
		}
		return
	}

	log.Error().Err(err).Msg("unhandled error")
	writeError(w, http.StatusInternalServerError, "Internal server error", "INTERNAL", "")
}

func writeJSON(w http.ResponseWriter, status int, data interface{}) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(data)
}

func writeError(w http.ResponseWriter, status int, message, code, details string) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(errorResponse{
		Error:   message,
		Code:    code,
		Message: details,
	})
}
