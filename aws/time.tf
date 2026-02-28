resource "time_static" "build_time" {
  triggers = {
    src_hash     = local.src_hash
    build_docker = local.build_docker
  }
}
