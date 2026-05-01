from django.contrib import admin
from .models import Department, StudyResource

@admin.register(Department)
class DepartmentAdmin(admin.ModelAdmin):
    list_display = ('name',)
    search_fields = ('name',)

@admin.register(StudyResource)
class StudyResourceAdmin(admin.ModelAdmin):
    list_display = ('title', 'department', 'semester', 'category', 'uploaded_at')
    list_filter = ('department', 'semester', 'category')
    search_fields = ('title', 'description')
