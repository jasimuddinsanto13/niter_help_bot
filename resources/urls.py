from django.urls import path
from .views import DepartmentListView, StudyResourceItemsView

urlpatterns = [
    path('', DepartmentListView.as_view(), name='department-list'),
    path('items/', StudyResourceItemsView.as_view(), name='resource-items'),
]
