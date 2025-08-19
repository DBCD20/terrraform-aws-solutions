# 🔥 Terraform - Delete IaC Identity Infrastructure

This Terraform module is used to **safely delete identity resources** such as IAM users, roles, and policies that were previously created using Infrastructure as Code (IaC). It's designed for secure, auditable, and controlled cleanup of cloud identity resources.


## 🚀 Purpose

Infrastructure environments evolve, and identity resources (e.g., IAM users or roles) can become obsolete or orphaned. This module helps ensure unused identities are properly removed, reducing risk and maintaining compliance.

## ⚙️ How to Use

### 1. Clone the repository

```bash
git clone https://github.com/your-org/tf-delete-iac-identity.git
cd tf-delete-iac-identity
```

## 🧪 Testing
Before using this module in production:

* Deploy in a sandbox or staging environment
* Use terraform plan to preview all changes
* Ensure you have backup or export of deleted resources (if needed)

## ❗ Disclaimer
This module is destructive by design. It should only be used by experienced cloud engineers with a clear understanding of the implications. The authors and maintainers are not responsible for unintended deletions.

---

Let me know if you’d like this adjusted for **GCP**, **Azure**, or if you want the Terraform code (`main.tf`, `variables.tf`, etc.) that pairs with this `README.md`.


## 📄 License
MIT License


