resource "aws_dynamodb_table" "Tdatabase" {
    name = var.dynamotablename
    billing_mode = "PAY_PER_REQUEST" # how do u want to pay
    hash_key = "id" # unique key hashkey is for fb
    attribute {
      name = "id"
      type = "S"
    }
}