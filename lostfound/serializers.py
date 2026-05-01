from rest_framework import serializers
from .models import LostFoundItem, LFComment

class LFCommentSerializer(serializers.ModelSerializer):
    replies = serializers.SerializerMethodField()

    class Meta:
        model = LFComment
        fields = ['id', 'user_name', 'text', 'created_at', 'parent', 'replies']

    def get_replies(self, obj):
        if obj.replies.exists():
            return LFCommentSerializer(obj.replies.all(), many=True).data
        return []

class LostFoundItemSerializer(serializers.ModelSerializer):
    comments = serializers.SerializerMethodField()
    comment_count = serializers.IntegerField(source='comments.count', read_only=True)

    class Meta:
        model = LostFoundItem
        fields = ['id', 'title', 'description', 'item_type', 'image', 'location', 'date', 'time', 'phone_number', 'created_at', 'author', 'comments', 'comment_count']

    def get_comments(self, obj):
        # Only get top-level comments for the initial list
        top_level_comments = obj.comments.filter(parent=None)
        return LFCommentSerializer(top_level_comments, many=True).data
