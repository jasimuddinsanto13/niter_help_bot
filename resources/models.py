from django.db import models

class Department(models.Model):
    name = models.CharField(max_length=100)
    image = models.ImageField(upload_to='dept_images/', null=True, blank=True)

    def __str__(self):
        return self.name

class StudyResource(models.Model):
    CATEGORY_CHOICES = [
        ('Class Notes', 'Class Notes'),
        ('Reference Books', 'Reference Books'),
        ('Final Questions', 'Final Questions'),
        ('CT Questions', 'CT Questions'),
        ('Lab Procedures', 'Lab Procedures'),
    ]

    SEMESTER_CHOICES = [(i, f'Semester {i}') for i in range(1, 9)]

    department = models.ForeignKey(Department, related_name='resources', on_delete=models.CASCADE)
    semester = models.IntegerField(choices=SEMESTER_CHOICES, default=1)
    category = models.CharField(max_length=50, choices=CATEGORY_CHOICES, default='Class Notes')
    title = models.CharField(max_length=200)
    description = models.TextField(blank=True, null=True)
    file = models.FileField(upload_to='study_resources/')
    uploaded_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.title} - {self.department.name} Sem {self.semester} ({self.category})"
