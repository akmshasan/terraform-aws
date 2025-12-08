resource "aws_instance" "this" {
  for_each = var.instances

  ami           = each.value.ami
  instance_type = each.value.instance_type
  subnet_id     = each.value.subnet_id
  key_name      = each.value.key_name
  user_data     = each.value.user_data

  vpc_security_group_ids = each.value.vpc_security_group_ids

  associate_public_ip_address = each.value.associate_public_ip_address

  monitoring              = each.value.monitoring
  disable_api_termination = each.value.disable_api_termination

  root_block_device {
    volume_size           = each.value.root_block_device.volume_size
    volume_type           = each.value.root_block_device.volume_type
    delete_on_termination = each.value.root_block_device.delete_on_termination
    encrypted             = each.value.root_block_device.encrypted
  }

  dynamic "ebs_block_device" {
    for_each = each.value.ebs_block_device
    content {
      device_name           = ebs_block_device.value.device_name
      volume_size           = ebs_block_device.value.volume_size
      volume_type           = ebs_block_device.value.volume_type
      delete_on_termination = ebs_block_device.value.delete_on_termination
      encrypted             = ebs_block_device.value.encrypted
    }
  }

  tags = merge(
    var.common_tags,
    each.value.tags,
    {
      Name = each.key
    }
  )

  lifecycle {
    ignore_changes = [ami]
  }
}
