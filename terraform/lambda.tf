## Archiving the Artifacts
data "archive_file" "lambda" {
  type        = "zip"
  source_dir  = "../src/HelloAPI/publish/"
  output_path = "./hello_api.zip"
  depends_on  = [null_resource.build_dotnet_lambda]
}

## IAM Permissions and Roles related to Lambda
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "hello_api_role" {
  name               = "hello_api_role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

## AWS Lambda Resources
resource "aws_lambda_function" "hello_api" {
  filename         = "hello_api.zip"
  function_name    = "hello_api"
  role             = aws_iam_role.hello_api_role.arn
  handler          = "HelloAPI"
  source_code_hash = data.archive_file.lambda.output_base64sha256
  runtime          = "dotnet8"
  depends_on       = [data.archive_file.lambda]
  environment {
    variables = {
      ASPNETCORE_ENVIRONMENT = "Development"
    }
  }
}
resource "aws_lambda_function_url" "hello_api_url" {
  function_name      = aws_lambda_function.hello_api.function_name
  authorization_type = "NONE"
}

resource "aws_lambda_permission" "hello_api_invoke" {
  statement_id  = "FunctionURLAllowPublicAccess"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.hello_api.function_name
  principal     = "*"
}

resource "aws_lambda_permission" "hello_api_url_invoke" {
  statement_id           = "FunctionURLAllowPublicAccess2"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.hello_api.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}