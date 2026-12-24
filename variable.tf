
variable "mytera_info" {
  description = "my-vpc"

  type = list(object({
    vpcname = string
    vpccidr = string

    subnet = list(object({
      subnetname = list(string)
      subnetcidr = list(string)
      subnetaz   = list(string)
    }))
  }))
}
