from django.urls import include, path

from apps.users.urls import urlpatterns as users_urls

urlpatterns = [
    path("", include(users_urls)),
]
