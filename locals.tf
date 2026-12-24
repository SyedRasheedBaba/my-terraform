
locals {
  vpc    = var.mytera_info[0]
  subnet = var.mytera_info[0].subnet[0]

  subnet_count = length(local.subnet.subnetname)
}
