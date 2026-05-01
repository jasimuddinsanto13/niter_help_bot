from rest_framework import serializers
from .models import Category, FoodItem, Order, OrderItem

class FoodItemSerializer(serializers.ModelSerializer):
    class Meta:
        model = FoodItem
        fields = '__all__'

class CategorySerializer(serializers.ModelSerializer):
    foods = FoodItemSerializer(many=True, read_only=True)
    class Meta:
        model = Category
        fields = '__all__'

class OrderItemSerializer(serializers.ModelSerializer):
    food_name = serializers.ReadOnlyField(source='food_item.name')
    class Meta:
        model = OrderItem
        fields = ['id', 'food_item', 'food_name', 'quantity', 'price']

class OrderSerializer(serializers.ModelSerializer):
    items = OrderItemSerializer(many=True, read_only=True)

    class Meta:
        model = Order
        fields = [
            'id', 'total_price', 'status', 'student_id',
            'phone_number', 'department', 'hall_room_number',
            'created_at', 'items'
        ]

    def create(self, validated_data):
        items_data = self.context.get('items_data')
        order = Order.objects.create(**validated_data)
        for item in items_data:
            food_item = FoodItem.objects.get(id=item['id'])
            OrderItem.objects.create(
                order=order,
                food_item=food_item,
                quantity=item['quantity'],
                price=food_item.price
            )
        return order
