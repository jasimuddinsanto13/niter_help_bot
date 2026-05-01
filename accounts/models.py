from django.contrib.auth.models import User
from django.db import models


class Profile(models.Model):
    DEPARTMENT_CHOICES = [
        ('sompoy', 'Sompoy'),
        ('finance', 'Finance'),
        ('admin', 'Admin'),
        ('development', 'Development'),
    ]

    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='profile')
    department = models.CharField(max_length=100, choices=DEPARTMENT_CHOICES, blank=True)
    image = models.ImageField(upload_to='profile_pics/', null=True, blank=True)

    def __str__(self):
        return f'{self.user.username} Profile'
