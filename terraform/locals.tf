locals {
  user_data = <<-EOT
    #!/bin/bash
    useradd -m ssm-basic
    passwd -d ssm-basic
    usermod -a -G adm ssm-basic
    # echo "#User rules for ssm-user" > /etc/sudoers.d/ssm-agent-users
  EOT
}
