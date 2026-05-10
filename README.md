# 🏗️ Terraform Lambda API — .NET 8 Minimal API + Terraform IaC

Deploy de uma .NET 8 Minimal API como AWS Lambda usando Terraform como Infrastructure as Code (IaC).

---

## 🎯 O que foi construído

Uma Minimal API .NET 8 deployada como Lambda com toda a infraestrutura provisionada via Terraform:
- IAM Role + Policies
- Lambda Function + Function URL pública
- CloudWatch Log Group
- Build automático do .NET no `terraform apply`

---

## 🏗️ Arquitetura

```
terraform apply
    │
    ├── [1] build.tf → dotnet publish (local-exec)
    ├── [2] lambda.tf → zip artifacts → upload para Lambda
    ├── [3] cloudwatch.tf → Log Group + permissões
    └── Output: Function URL pública
```

---

## 🛠️ Stack

| Tecnologia | Uso |
|------------|-----|
| .NET 8 Minimal API | Aplicação serverless |
| AWS Lambda | Compute serverless |
| Terraform | Infrastructure as Code |
| CloudWatch | Logs |

---

## 📁 Estrutura

```
terraform-lambda-api/
├── README.md
├── src/
│   └── HelloAPI/           ← .NET 8 Minimal API
│       ├── Program.cs
│       └── Controllers/
└── terraform/
    ├── providers.tf        ← Provider AWS
    ├── build.tf            ← dotnet publish (local-exec)
    ├── lambda.tf           ← IAM + Lambda + Function URL
    ├── cloudwatch.tf       ← Log Group + permissões
    └── outputs.tf          ← Imprime a URL no terminal
```

---

## ☁️ Recursos AWS provisionados pelo Terraform

| Recurso | Nome |
|---------|------|
| Lambda Function | `hello_api` |
| Lambda Function URL | pública (auth: NONE) |
| IAM Role | `hello_api_role` |
| IAM Policy | `log_policy` |
| CloudWatch Log Group | `/aws/lambda/hello_api` (7 dias) |

---

## 🚀 Como deployar

**Pré-requisitos:** .NET 8 SDK, Terraform, AWS CLI configurado

```bash
cd terraform

# Inicializar
terraform init

# Verificar o que será criado
terraform plan

# Deploy completo (build + provision)
terraform apply -auto-approve
```

O output mostrará a URL do Lambda:
```
hello_api_url = "https://xxxx.lambda-url.us-east-1.on.aws/"
```

**Destruir todos os recursos:**
```bash
terraform destroy -auto-approve
```

---

## 🔑 Como o Terraform faz o build

O `build.tf` usa um `null_resource` com `local-exec` para rodar o `dotnet publish` localmente antes de criar o Lambda:

```hcl
resource "null_resource" "build_dotnet_lambda" {
  provisioner "local-exec" {
    command = <<EOT
      dotnet restore ../src/HelloAPI/HelloAPI.csproj
      dotnet publish ../src/HelloAPI/HelloAPI.csproj -c Release -r linux-x64 --self-contained false -o ../src/HelloAPI/publish
    EOT
    interpreter = ["bash", "-c"]
  }
  triggers = {
    always_run = "${timestamp()}"  # roda sempre no apply
  }
}
```

O `archive_file` então zipa os artefatos e o `aws_lambda_function` faz o upload.

