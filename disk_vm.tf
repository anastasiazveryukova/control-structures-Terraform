resource "yandex_compute_disk" "storage_disk" {
  count = 3
  name       = "storage-disk-${tostring(count.index+1)}"
  zone       = var.default_zone
  size       = 1
}
resource "yandex_compute_instance" "storage" {  
  name        = "storage"
  
   
  dynamic "secondary_disk" {
    for_each = { for s in yandex_compute_disk.storage_disk[*]: s.name=> s }
    content {
        disk_id=secondary_disk.value.id
    }
  }

  resources {
    cores         = var.vm_cores
    memory        = var.vm_memory
    core_fraction = var.vm_core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
    }
  }

  metadata = local.ssh_keys_and_serial_port

  scheduling_policy {
    preemptible = true
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.develop.id
    nat       = true
  }

  allow_stopping_for_update = true

}
