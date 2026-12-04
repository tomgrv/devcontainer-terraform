output "id" {
  description = "Repository id on the forge."
  value       = gitlab_project.this.id
}

output "web_url" {
  description = "Repository web URL."
  value       = gitlab_project.this.web_url
}

output "clone_url" {
  description = "HTTPS clone URL."
  value       = gitlab_project.this.http_url_to_repo
}
