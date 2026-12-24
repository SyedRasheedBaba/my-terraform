output "vpcid" {
    value = aws_vpc.teravpc.id
  
}

output "subnetid" {
  value = aws_subnet.subnets[*].id
}

output "routeid" {
    value = aws_route_table.my-route-table.id
  
}

output "internetgatewayid" {
    value = aws_internet_gateway.my-internet.id
  
}

output "securitygatewayid" {
    
    value = aws_security_group.my-sg.id
  
}