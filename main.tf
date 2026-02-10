# secret data

resource "aws_secretsmanager_secret" "db_secret" {
  name        = "my-db-secret"
  description = "Database credentials stored securely"
}

# seceret value

resource "aws_secretsmanager_secret_version" "db_secret_value" {
  secret_id = aws_secretsmanager_secret.db_secret.id

  secret_string = jsonencode({
    username = "admin"
    password = "MyStrongPassword@123"
  })
}

# create iam user 

resource "aws_iam_user" "secret_user" {
  name = "secret-manager-user"
}

# iam police to read only access

resource "aws_iam_policy" "secret_read_policy" {
  name        = "SecretsManagerReadPolicy"
  description = "Allow read access to a specific secret"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = aws_secretsmanager_secret.db_secret.arn
      }
    ]
  })
}

# attach policy to iam user

resource "aws_iam_user_policy_attachment" "attach_policy" {
  user       = aws_iam_user.secret_user.name
  policy_arn = aws_iam_policy.secret_read_policy.arn
}