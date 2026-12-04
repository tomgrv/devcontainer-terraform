output "id" {
  description = "Repository id on the forge."
  value       = github_repository.this.repo_id
}

output "web_url" {
  description = "Repository web URL."
  value       = github_repository.this.html_url
}

output "clone_url" {
  description = "HTTPS clone URL."
  value       = github_repository.this.http_clone_url
}
