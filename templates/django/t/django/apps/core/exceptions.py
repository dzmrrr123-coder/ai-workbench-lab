from rest_framework import status
from rest_framework.views import exception_handler


def custom_exception_handler(exc, context):
    response = exception_handler(exc, context)

    if response is not None:
        custom_response = {
            "error": True,
            "status_code": response.status_code,
            "message": "An error occurred",
            "details": response.data,
        }

        if response.status_code == status.HTTP_400_BAD_REQUEST:
            custom_response["message"] = "Validation error"
        elif response.status_code == status.HTTP_401_UNAUTHORIZED:
            custom_response["message"] = "Authentication required"
        elif response.status_code == status.HTTP_403_FORBIDDEN:
            custom_response["message"] = "Permission denied"
        elif response.status_code == status.HTTP_404_NOT_FOUND:
            custom_response["message"] = "Resource not found"
        elif response.status_code >= 500:
            custom_response["message"] = "Internal server error"

        response.data = custom_response

    return response
