job "acumen" {
  datacenters = ["acumen-dc"]
  type        = "service"
  namespace   = "platform"
  priority    = 50

  update {
    max_parallel = 1
    stagger      = "30s"
  }

  group "acumen" {
    count = 1

    constraint {
      attribute = "${attr.unique.hostname}"
      value     = "AC-Worker-04"
    }

    network {
      port "http" {
        static       = 3000
        to           = 3000
        host_network = "private"
      }
    }

    ephemeral_disk {
      size = 300
    }

    restart {
      attempts = 2
      interval = "30m"
      delay    = "15s"
      mode     = "fail"
    }

    reschedule {
      delay          = "30s"
      delay_function = "exponential"
      max_delay      = "1h"
      unlimited      = true
    }

    migrate {
      max_parallel     = 1
      health_check     = "checks"
      min_healthy_time = "10s"
      healthy_deadline = "5m"
    }

    update {
      max_parallel      = 1
      health_check      = "task_states"
      min_healthy_time  = "30s"
      healthy_deadline  = "5m"
      progress_deadline = "10m"
      stagger           = "30s"
    }

    service {
      name      = "acumen"
      port      = "http"
      provider  = "consul"
      tags      = ["apps", "logs.promtail"]
      on_update = "require_healthy"
    }

    task "acumen" {
      driver = "docker"

      config {
        image       = "h4rb0r.acm.acumen-strategy.com/acumen-advisory/acumen:IMAGE_TAG_PLACEHOLDER"
        ports       = ["http"]
        dns_servers = ["172.17.0.1", "8.8.8.8", "8.8.4.4", "1.1.1.1"]
      }

      env {
        PORT     = "3000"
        HOSTNAME = "0.0.0.0"
      }

      resources {
        cpu    = 200
        memory = 270
      }

      logs {
        max_files     = 10
        max_file_size = 10
      }

      kill_timeout = "5s"
    }
  }
}
