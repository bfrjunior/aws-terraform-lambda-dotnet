resource "null_resource" "build_dotnet_lambda" {
  provisioner "local-exec" {
    command     = <<EOT
    /home/fernando/.dotnet/dotnet restore ../src/HelloAPI/HelloAPI.csproj
    /home/fernando/.dotnet/dotnet publish ../src/HelloAPI/HelloAPI.csproj -c Release -r linux-x64 --self-contained false -o ../src/HelloAPI/publish
    
    EOT
    interpreter = ["bash", "-c"]
  }
  triggers = {
    always_run = "${timestamp()}"
  }
}