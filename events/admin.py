from django.contrib import admin
from .models import Event, Comment

class CommentInline(admin.TabularInline):
    model = Comment
    extra = 1

@admin.register(Event)
class EventAdmin(admin.ModelAdmin):
    list_display = ('title', 'date', 'time', 'venue', 'created_at')
    search_fields = ('title', 'description', 'venue')
    list_filter = ('date', 'venue')
    inlines = [CommentInline]

@admin.register(Comment)
class CommentAdmin(admin.ModelAdmin):
    list_display = ('user_name', 'event', 'created_at')
    list_filter = ('created_at', 'event')
    search_fields = ('text', 'user_name')
