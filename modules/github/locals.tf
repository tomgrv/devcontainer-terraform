locals {
  labels       = var.labels != null ? var.labels : jsondecode(file("${path.module}/../../.github/labels.json"))
  template_url = var.template == null ? null : coalesce(var.template.url, "https://github.com/${var.template.owner}/${var.template.repository}.git")
}
