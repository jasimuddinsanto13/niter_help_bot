from django.contrib import admin
from .models import LostFoundItem, LFComment

class LFCommentInline(admin.TabularInline):
    model = LFComment
    extra = 1

@admin.register(LostFoundItem)
class LostFoundItemAdmin(admin.ModelAdmin):
    list_display = ('title', 'item_type', 'location', 'date', 'created_at')
    list_filter = ('item_type', 'date')
    search_fields = ('title', 'description', 'location', 'phone_number')
    inlines = [LFCommentInline]

@admin.register(LFComment)
class LFCommentAdmin(admin.ModelAdmin):
    list_display = ('user_name', 'post', 'parent', 'created_at')
