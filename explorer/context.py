from .views import is_curator


def role(request):
    return {"is_curator": is_curator(request.user)}
