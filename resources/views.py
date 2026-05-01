from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from .models import Department, StudyResource
from rest_framework import serializers

class DepartmentSerializer(serializers.ModelSerializer):
    class Meta:
        model = Department
        fields = '__all__'

class StudyResourceSerializer(serializers.ModelSerializer):
    class Meta:
        model = StudyResource
        fields = '__all__'

class DepartmentListView(APIView):
    def get(self, request):
        departments = Department.objects.all()
        serializer = DepartmentSerializer(departments, many=True)
        return Response(serializer.data)

class StudyResourceItemsView(APIView):
    def get(self, request):
        dept_name = request.query_params.get('department')
        semester = request.query_params.get('semester')
        category = request.query_params.get('category')

        resources = StudyResource.objects.all()
        if dept_name:
            resources = resources.filter(department__name=dept_name)
        if semester:
            resources = resources.filter(semester=semester)
        if category:
            resources = resources.filter(category=category)

        serializer = StudyResourceSerializer(resources, many=True)
        return Response(serializer.data)
