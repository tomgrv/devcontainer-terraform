variable "namespace_id" {
  description = "Group or user namespace id; null uses the token owner's personal namespace."
  type        = number
  default     = null
}
