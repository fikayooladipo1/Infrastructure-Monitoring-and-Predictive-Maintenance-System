# Infrastructure Monitoring and Predictive Maintenance System

A comprehensive Clarity smart contract system for managing infrastructure monitoring, predictive maintenance, and public safety coordination.

## Overview

This system provides a decentralized platform for:
- **Sensor Network Management**: Register and monitor IoT sensors across infrastructure assets
- **Structural Health Monitoring**: Track real-time condition data and health metrics
- **Maintenance Scheduling**: Coordinate repair schedules and maintenance activities
- **Risk Assessment**: Transparent condition reporting and risk evaluation
- **Emergency Response**: Public safety coordination and alert systems
- **Asset Management**: Long-term capital planning and asset lifecycle tracking

## Architecture

The system consists of five interconnected smart contracts:

### 1. Sensor Registry (`sensor-registry.clar`)
- Manages sensor registration and metadata
- Tracks sensor locations, types, and operational status
- Handles sensor ownership and access permissions

### 2. Health Monitor (`health-monitor.clar`)
- Processes sensor data and health metrics
- Calculates structural health scores
- Maintains historical condition records

### 3. Maintenance Scheduler (`maintenance-scheduler.clar`)
- Manages maintenance schedules and work orders
- Tracks repair history and completion status
- Coordinates maintenance team assignments

### 4. Risk Assessor (`risk-assessor.clar`)
- Evaluates infrastructure risk levels
- Generates public safety alerts
- Maintains risk assessment history

### 5. Asset Manager (`asset-manager.clar`)
- Manages infrastructure asset registry
- Tracks asset lifecycle and depreciation
- Supports capital planning decisions

## Key Features

- **Decentralized Monitoring**: No single point of failure
- **Transparent Reporting**: Public access to safety-critical information
- **Automated Alerts**: Smart contract-based emergency notifications
- **Immutable Records**: Blockchain-based audit trail
- **Scalable Architecture**: Modular design for easy expansion

## Data Types

- **Sensors**: Location, type, status, calibration data
- **Health Metrics**: Structural scores, trend analysis, thresholds
- **Maintenance Records**: Schedules, work orders, completion status
- **Risk Assessments**: Severity levels, public safety impacts
- **Assets**: Infrastructure inventory, lifecycle data, valuations

## Usage

1. **Register Infrastructure Assets**: Add buildings, bridges, utilities to the system
2. **Deploy Sensor Networks**: Register IoT sensors for monitoring
3. **Monitor Health Data**: Continuous structural health assessment
4. **Schedule Maintenance**: Proactive maintenance planning
5. **Assess Risks**: Real-time risk evaluation and alerts
6. **Generate Reports**: Transparent public safety reporting

## Testing

Run the test suite with:
\`\`\`bash
npm test
\`\`\`

Tests cover all contract functions, edge cases, and integration scenarios.

## Configuration

- `Clarinet.toml`: Clarinet project configuration
- `package.json`: Node.js dependencies and scripts
- Test files use Vitest framework for comprehensive coverage

## Security Considerations

- Access control for sensitive operations
- Data validation and error handling
- Emergency override capabilities
- Audit trail maintenance
