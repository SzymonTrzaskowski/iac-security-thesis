resource "aws_cloudtrail" "main" {
  name                          = "${var.project}-trail"
  s3_bucket_name                = aws_s3_bucket.logs.id
  s3_key_prefix                 = "cloudtrail"
  include_global_service_events = true
  is_multi_region_trail         = true
  kms_key_id                    = aws_kms_key.main.arn

  # B25 (K7) - poprawione: walidacja integralnosci logow wlaczona
  enable_log_file_validation = true
}
