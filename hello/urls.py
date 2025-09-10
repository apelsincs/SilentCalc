from django.urls import path
from . import views

app_name = 'hello'

urlpatterns = [
    path('hello/', views.hello_world, name='hello_world'),
    path('health/', views.health_check, name='health_check'),
]
