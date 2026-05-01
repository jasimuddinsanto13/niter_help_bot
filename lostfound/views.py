from rest_framework import viewsets, status
from rest_framework.response import Response
from rest_framework.decorators import action
from .models import LostFoundItem, LFComment
from .serializers import LostFoundItemSerializer, LFCommentSerializer

class LostFoundViewSet(viewsets.ModelViewSet):
    queryset = LostFoundItem.objects.all().order_by('-created_at')
    serializer_class = LostFoundItemSerializer

    @action(detail=True, methods=['post'])
    def add_comment(self, request, pk=None):
        post = self.get_object()
        user_name = request.data.get('user_name', 'Guest')
        text = request.data.get('text')
        parent_id = request.data.get('parent_id')

        if not text:
            return Response({'error': 'Comment text is required'}, status=status.HTTP_400_BAD_REQUEST)

        parent = None
        if parent_id:
            try:
                parent = LFComment.objects.get(id=parent_id)
            except LFComment.DoesNotExist:
                pass

        comment = LFComment.objects.create(
            post=post,
            parent=parent,
            user_name=user_name,
            text=text
        )
        return Response(LFCommentSerializer(comment).data, status=status.HTTP_201_CREATED)
