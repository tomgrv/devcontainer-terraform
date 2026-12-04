output "id" {
  description = "Repository id on the forge."
  value       = forgejo_repository.this.id
}

output "web_url" {
  description = "Repository web URL."
  value       = forgejo_repository.this.html_url
}

output "clone_url" {
  description = "HTTPS clone URL."
  value       = forgejo_repository.this.clone_url
}
