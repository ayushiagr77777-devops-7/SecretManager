# ------------------------------------------------------------------
# TFLint settings (Bonus D)
# TFLint finds mistakes "terraform validate" misses, for example
# invalid EC2 instance types or unused variables.
#
# After installing tflint, run ONCE:   tflint --init
# (downloads the AWS rules plugin listed below)
# ------------------------------------------------------------------

config {
  # Also check the modules we write ourselves (not downloaded ones)
  call_module_type = "local"
}

# General Terraform best-practice rules
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

# AWS-specific rules (e.g. "t3.mediumm" is not a real instance type)
plugin "aws" {
  enabled = true
  version = "0.38.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}
