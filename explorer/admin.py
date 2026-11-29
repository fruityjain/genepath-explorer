from django.contrib import admin

from . import models

for m in (models.Organism, models.Platform, models.Dataset, models.Condition, models.Biospecimen,
          models.Gene, models.ExpressionResult, models.Pathway, models.GenePathway,
          models.SavedGeneList, models.SavedGeneListItem, models.UserProfile):
    admin.site.register(m)
