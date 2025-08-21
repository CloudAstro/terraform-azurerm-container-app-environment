# Azure Container Apps Environment Terraform Module

[![Changelog](https://img.shields.io/badge/changelog-release-green.svg)](CHANGELOG.md) [![Notice](https://img.shields.io/badge/notice-copyright-blue.svg)](NOTICE) [![MIT License](https://img.shields.io/badge/license-MIT-orange.svg)](LICENSE) [![OpenTofu Registry](https://img.shields.io/badge/opentofu-registry-yellow.svg)](https://search.opentofu.org/module/CloudAstro/container-app-environment/azurerm/)

This module manages the creation and configuration of an Azure Container App Environment. It supports network isolation, Azure Virtual Network integration, Dapr components,storage configuration, scaling, and secure communication for containerized applications.

## Features

- **Managed Environment for Container Apps:** Deploy and manage Azure Container Apps with minimal infrastructure overhead.
- **Dapr Component Integration:** Register and manage Dapr components for building stateful and stateless microservices.
- **Networking and Security:** Enable network isolation and Azure Virtual Network integration for secure connectivity and network policies.
- **Storage Configuration:** Manage Azure Storage shares integrated into the environment for persistent storage needs.
- **Scalability and Monitoring:** Support autoscaling of container workloads and integrate with monitoring solutions for enhanced insights.
- **Flexible Configurations:** Configure custom tags, Dapr settings, and other options to tailor the environment to your needs.

## Example Usage

This example provisions an Azure Container App Environment with Dapr enabled, storage configured and custom tags for environment tracking.
