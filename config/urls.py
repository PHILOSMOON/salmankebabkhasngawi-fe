from django.conf import settings
from django.urls import include, path

urlpatterns = [path("", include("portal.urls"))]

if settings.HAS_PROMETHEUS:
    urlpatterns += [path("", include("django_prometheus.urls"))]