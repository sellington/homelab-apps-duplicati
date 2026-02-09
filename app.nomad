job "duplicati" {
  datacenters = ["homelab"]
  type        = "service"

  group "app" {
    count = 1

    network {
      port "http" {
        to = 8200
      }
    }

    task "server" {
      driver = "docker"

      config {
        image = "lscr.io/linuxserver/duplicati@sha256:a8d3a1f908bbf3253f1718b9568088277a3766e18f419cf2a6cd93d40f420c93"
        ports = ["http"]
        volumes = [
          "/opt/homelab/services/duplicati/config:/config",
          "/mnt/storage/backups/duplicati:/backups",
          # Source mounts for backup
          "/opt/homelab:/source/homelab:ro",
          "/mnt/storage:/source/storage:ro"
        ]
      }

      env {
        PUID = "0" # Duplicati often needs root to read system files
        PGID = "1000"
        TZ   = "America/New_York"
        SETTINGS_ENCRYPTION_KEY = "UINKoaW8ubBu9BeJluefqU/2TZBMBS6Hl5oeusVtEto="
        CLI_ARGS = "--webservice-allowed-hostnames=* --webservice-password=IX9L4sIuAsX4lbH8"
      }

      service {
        name = "duplicati"
        port = "http"
        tags = [
          "traefik.enable=true",
          "traefik.http.routers.duplicati.rule=Host(`backups.lab.sellingtron.com`)",
          "traefik.http.routers.duplicati.entrypoints=websecure",
          "traefik.http.routers.duplicati.tls.certresolver=letsencrypt"
        ]
      }

      resources {
        cpu    = 200
        memory = 512
      }
    }
  }
}
