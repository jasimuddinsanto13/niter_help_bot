from rest_framework import viewsets, status
from rest_framework.response import Response
from django.db import transaction
from .models import Category, FoodItem, Order
from .serializers import CategorySerializer, FoodItemSerializer, OrderSerializer

class CategoryViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Category.objects.all()
    serializer_class = CategorySerializer

class FoodItemViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = FoodItem.objects.all()
    serializer_class = FoodItemSerializer

class OrderViewSet(viewsets.ModelViewSet):
    queryset = Order.objects.all().order_by('-created_at')
    serializer_class = OrderSerializer

    def get_queryset(self):
        queryset = Order.objects.all().order_by('-created_at')
        student_id = self.request.query_params.get('student_id')
        if student_id:
            queryset = queryset.filter(student_id=student_id)
        return queryset

    def create(self, request, *args, **kwargs):
        items_data = request.data.get('items')
        if not items_data or not isinstance(items_data, list):
            return Response({'error': 'Invalid items list'}, status=status.HTTP_400_BAD_REQUEST)

        try:
            with transaction.atomic():
                serializer = self.get_serializer(data=request.data, context={'items_data': items_data})
                serializer.is_valid(raise_exception=True)

                # Assign user if logged in
                if request.user.is_authenticated:
                    order = serializer.save(user=request.user)
                else:
                    order = serializer.save()

                return Response(serializer.data, status=status.HTTP_201_CREATED)
        except Exception as e:
            return Response({'error': str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
