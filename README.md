# DockWasher - Powerful Docker Data Cleaner

![Bash Version](https://img.shields.io/badge/bash-4.0%2B-blue)
![License](https://img.shields.io/badge/license-MIT-green)

Powerful and **destructive** Bash script that **removes all Docker containers, images, volumes, and user-defined networks** from the currently selected Docker environment.

DockWasher is designed to give you a completely clean Docker environment — useful when troubleshooting, starting fresh, or reclaiming disk space.

> **WARNING:** This script permanently deletes Docker containers, images, volumes, networks, and build cache. All associated data, including persistent application data stored in Docker volumes, will be lost. Use with extreme caution.

---

## Features

* Checks whether Docker is installed and accessible.
* Verifies that the Docker daemon is running.
* Displays the currently selected Docker context.
* Stops all running containers.
* Removes all containers.
* Force deletes all Docker images.
* Deletes all Docker volumes, including named and anonymous volumes.
* Removes all user-defined Docker networks.
* Explicitly removes Docker build cache.
* Performs a full `docker system prune` including volumes.
* Handles empty Docker resources without unnecessary errors.
* Reports individual cleanup failures.
* Displays the final cleanup execution status.
* Uses a function-based architecture for modularity and maintainability.
* Includes an interactive confirmation prompt to prevent accidental execution.

---

## Usage

1. Clone or download this repository:

```bash
git clone https://github.com/neoslab/dockwasher.git
cd dockwasher
```

2. Make the script executable:

```bash
chmod +x dockwasher.sh
```

3. Run the script:

```bash
./dockwasher.sh
```

4. Review the Docker context and confirm when prompted:

```text
======================================
       DOCKWASHER - WARNING
======================================

Docker context: default

This operation will permanently delete:
  - All containers
  - All Docker images
  - All Docker volumes
  - All user-defined networks
  - Docker build cache

WARNING: This operation is irreversible!

Are you sure? (y/N): y
```

Only lowercase `y` will authorize the cleanup.

---

## Requirements

* Docker CLI must be installed and available in PATH.
* Docker daemon must be running and accessible.
* Bash 4.0 or newer.
* `mapfile` support.
* Appropriate Docker permissions.
* Linux/macOS or a compatible Bash environment (including WSL).

**Note:** macOS users may need to install a newer Bash version because the default system Bash is commonly version 3.2.

---

## Function Architecture

DockWasher uses a modular, function-based architecture to separate validation, confirmation, cleanup operations, and execution control.

### Available Functions

| Function | Description |
|---|---|
| `check_docker()` | Validates Docker installation and daemon availability. |
| `show_warning()` | Displays the warning and active Docker context. |
| `confirm_cleanup()` | Requests explicit user confirmation. |
| `cleanup_step()` | Executes cleanup operations and tracks failures. |
| `stop_containers()` | Stops all running containers. |
| `remove_containers()` | Removes all containers. |
| `remove_images()` | Force removes all Docker images. |
| `remove_volumes()` | Removes all Docker volumes. |
| `remove_networks()` | Removes user-defined Docker networks. |
| `remove_build_cache()` | Removes Docker build cache. |
| `system_prune()` | Performs the final Docker system prune. |
| `show_report()` | Displays the final cleanup status. |
| `dockwasher()` | Controls the complete cleanup workflow. |
| `main()` | Main script entry point. |

---

## Safety Mechanisms

The script includes several safety mechanisms to reduce the risk of accidental data loss.

### 1. Docker Availability Check

Before performing any operation, DockWasher verifies that Docker is installed and accessible:

```bash
if ! command -v docker >/dev/null 2>&1; 
then
    echo "Error: Docker is not installed or not in PATH."
    return 1
fi
```

### 2. Docker Daemon Validation

The script checks whether the Docker daemon is available:

```bash
if ! docker info >/dev/null 2>&1;
then
    echo "Error: Docker daemon is unavailable."
    return 1
fi
```

### 3. Docker Context Awareness

DockWasher displays the currently selected Docker context before cleanup:

```bash
context=$(docker context show)
echo "Docker context: $context"
```

**Important:** Docker contexts can point to remote Docker daemons. Always verify the selected context before confirming the operation.

### 4. Confirmation Prompt

Before performing any destructive operation, the script requests explicit confirmation:

```bash
read -r -p "Are you sure? (y/N): " confirm

if [[ "$confirm" != "y" ]]; 
then
    echo "Aborted."
    return 1
fi
```

Only lowercase `y` allows the cleanup to proceed.

### 5. Error Handling

Each cleanup operation is executed independently through the `cleanup_step()` function.

If an operation fails, DockWasher records the failure and continues with subsequent cleanup operations where possible.

At the end, the script reports whether cleanup completed successfully or encountered errors.

---

## What Will Be Deleted?

| Resource | Deleted? |
|---|---|
| Running Containers | Yes (stopped first) |
| Stopped Containers | Yes |
| Docker Images | Yes (including tagged and untagged images) |
| Named Volumes | Yes |
| Anonymous Volumes | Yes |
| User-defined Networks | Yes |
| Default Networks | No (`bridge`, `host`, `none`) |
| Build Cache | Yes |
| Unused Docker Resources | Yes (via `docker system prune`) |
| Docker CLI Configuration | No |
| Docker Installation | No |

**Note:** All Docker volumes are explicitly targeted, including named volumes containing persistent application data. Removing containers and images does not preserve that data.

---

## Disclaimer

This script is **destructive and irreversible**.

Once executed, all targeted Docker resources managed by the selected Docker daemon will be permanently deleted, including:

* Containers and their writable layers.
* Docker images.
* Named and anonymous volumes.
* User-defined Docker networks.
* Docker build cache.

The script does not uninstall Docker or delete Docker CLI configuration and credentials.

It also does not explicitly remove every possible Docker resource, such as Swarm secrets, configs, or the Swarm configuration itself.

**Remote Docker environments:** If your active Docker context points to a remote server, the cleanup will affect that remote environment instead of your local Docker installation.

Make sure you have backups of important containers, images, and volumes before proceeding.

Use only when you're absolutely sure you want to wipe your Docker environment.

---

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository.
2. Create a new branch (`git checkout -b feature/your-feature`).
3. Make your changes and commit them (`git commit -m "Add your feature"`).
4. Push to your branch (`git push origin feature/your-feature`).
5. Open a pull request with a clear description of your changes.

Ensure your code follows standard Bash scripting practices and includes appropriate tests.

---

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

---

## Contact

For any issues, suggestions, or questions regarding the project, please open a new issue on the official GitHub repository or reach out directly through the [GitHub Issues](issues) page for further assistance and follow-up.