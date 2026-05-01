from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import LostFoundViewSet

router = DefaultRouter()
router.register(r'', LostFoundViewSet)

urlpatterns = [
    path('', include(router.urls)),
]
