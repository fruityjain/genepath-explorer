from django.contrib.auth import views as auth_views
from django.urls import path

from . import views

urlpatterns = [
    path("", views.home, name="home"),
    path("datasets/", views.dataset_list, name="dataset_list"),
    path("datasets/<int:pk>/", views.dataset_detail, name="dataset_detail"),
    path("datasets/new/", views.dataset_create, name="dataset_new"),
    path("datasets/<int:pk>/edit/", views.dataset_edit, name="dataset_edit"),
    path("datasets/<int:pk>/delete/", views.dataset_delete, name="dataset_delete"),

    path("genes/", views.gene_search, name="gene_search"),
    path("api/genes/autocomplete/", views.gene_autocomplete, name="gene_autocomplete"),

    path("pathways/", views.pathway_list, name="pathway_list"),
    path("pathways/new/", views.pathway_edit, name="pathway_new"),
    path("pathways/<int:pk>/", views.pathway_detail, name="pathway_detail"),
    path("pathways/<int:pk>/edit/", views.pathway_edit, name="pathway_edit"),
    path("pathways/<int:pk>/delete/", views.pathway_delete, name="pathway_delete"),
    path("pathways/<int:pk>/add-gene/", views.pathway_add_gene, name="pathway_add_gene"),
    path("pathways/<int:pk>/remove-gene/<int:mapping_id>/", views.pathway_remove_gene, name="pathway_remove_gene"),

    path("lists/", views.gene_lists, name="gene_lists"),
    path("lists/<int:pk>/edit/", views.gene_list_edit, name="gene_list_edit"),
    path("lists/<int:pk>/delete/", views.gene_list_delete, name="gene_list_delete"),
    path("lists/<int:pk>/export.csv", views.gene_list_export, name="gene_list_export"),
    path("api/lists/add-gene/", views.list_add_gene, name="list_add_gene"),
    path("api/lists/items/<int:item_id>/remove/", views.list_remove_gene, name="list_remove_gene"),

    path("curator/upload/", views.upload_expression, name="upload_expression"),
    path("curator/results/<int:pk>/edit/", views.result_edit, name="result_edit"),
    path("curator/results/<int:pk>/delete/", views.result_delete, name="result_delete"),
    path("curator/conditions/<int:pk>/edit/", views.condition_edit, name="condition_edit"),
    path("curator/conditions/<int:pk>/delete/", views.condition_delete, name="condition_delete"),
    path("curator/specimens/<int:pk>/edit/", views.specimen_edit, name="specimen_edit"),
    path("curator/specimens/<int:pk>/delete/", views.specimen_delete, name="specimen_delete"),
    path("reference/", views.reference_data, name="reference_data"),
    path("reference/<str:tab>/<int:pk>/delete/", views.reference_delete, name="reference_delete"),

    path("login/", auth_views.LoginView.as_view(template_name="explorer/login.html"), name="login"),
    path("logout/", auth_views.LogoutView.as_view(), name="logout"),
    path("register/", views.register, name="register"),
]
