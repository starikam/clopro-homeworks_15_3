output "public_ip" {
  value = yandex_compute_instance.public.network_interface[0].nat_ip_address
}

output "private_ip" {
  value = yandex_compute_instance.private.network_interface[0].ip_address
}

output "nat_public_ip" {
  value = yandex_compute_instance.nat.network_interface[0].nat_ip_address
}

output "private_route" {
  value = {
    destination = one(yandex_vpc_route_table.private.static_route).destination_prefix
    next_hop    = one(yandex_vpc_route_table.private.static_route).next_hop_address
  }
}
