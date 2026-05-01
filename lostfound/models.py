from django.db import models
from django.contrib.auth.models import User

class LostFoundItem(models.Model):
    ITEM_TYPES = [
        ('Lost', 'Lost'),
        ('Found', 'Found'),
    ]

    title = models.CharField(max_length=200)
    description = models.TextField()
    item_type = models.CharField(max_length=10, choices=ITEM_TYPES, default='Lost')
    image = models.ImageField(upload_to='lostfound_images/', null=True, blank=True)
    location = models.CharField(max_length=255)
    date = models.DateField()
    time = models.TimeField()
    phone_number = models.CharField(max_length=15)
    created_at = models.DateTimeField(auto_now_add=True)
    author = models.ForeignKey(User, on_delete=models.CASCADE, related_name='lostfound_posts', null=True, blank=True)

    def __str__(self):
        return f"[{self.item_type}] {self.title}"

class LFComment(models.Model):
    post = models.ForeignKey(LostFoundItem, on_delete=models.CASCADE, related_name='comments')
    parent = models.ForeignKey('self', on_delete=models.CASCADE, null=True, blank=True, related_name='replies')
    user_name = models.CharField(max_length=100, default="Guest")
    text = models.TextField()
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Comment by {self.user_name} on {self.post.title}"
