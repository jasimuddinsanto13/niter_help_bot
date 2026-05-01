from rest_framework import viewsets, status
from rest_framework.response import Response
from rest_framework.decorators import action
from .models import Event, Comment
from .serializers import EventSerializer, CommentSerializer

class EventViewSet(viewsets.ModelViewSet):
    queryset = Event.objects.all().order_by('-created_at')
    serializer_class = EventSerializer

    @action(detail=True, methods=['post'])
    def add_comment(self, request, pk=None):
        event = self.get_object()
        user_name = request.data.get('user_name', 'Guest')
        text = request.data.get('text')

        if not text:
            return Response({'error': 'Comment text is required'}, status=status.HTTP_400_BAD_REQUEST)

        comment = Comment.objects.create(
            event=event,
            user=request.user if request.user.is_authenticated else None,
            user_name=user_name,
            text=text
        )
        return Response(CommentSerializer(comment).data, status=status.HTTP_201_CREATED)
