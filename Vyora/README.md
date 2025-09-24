# Vyora - Decentralized Space Colony Management Protocol

## Overview

Vyora is a sophisticated smart contract system built on the Stacks blockchain that manages succession protocols and resource allocation for space colony operations. The protocol provides a decentralized approach to interplanetary colony safety, enabling automated succession protocols when colonies lose contact with Earth command.

## Table of Contents

## Features

### Core Capabilities
- **Colony Management**: Establish and manage space colonies with designated mission commanders
- **Resource Allocation**: Distribute critical resources and supplies among colonists
- **Succession Protocol**: Automated emergency protocols when Earth contact is lost
- **Supply Chain Tracking**: Track various resource types (fusion cores, life support, quantum metals, etc.)
- **Earth Communication**: Regular check-in system with configurable intervals
- **Mission Logging**: Optional mission logging for documentation and operations tracking

### Safety Features
- **Timeout Monitoring**: Automatic protocol activation after missed Earth communications
- **Commander Authorization**: Only designated mission commanders can execute succession protocols
- **Resource Validation**: Comprehensive input validation for all colony parameters
- **Anti-Manipulation**: Protection against unauthorized access and resource reallocation

## Architecture

The Stellaris protocol consists of three main data structures:

1. **Colonies Map**: Core colony data and operational status
2. **Colonists Map**: Individual colonist assignments and resource allocations
3. **Governor Metrics**: Communication tracking and mission rotation schedules

## Constants & Validation

### Resource Types
The protocol supports six validated resource categories:
- `FUSION-CORES` - Primary energy systems
- `LIFE-SUPPORT` - Atmospheric and life maintenance systems
- `QUANTUM-METALS` - Advanced construction materials
- `TERRAFORMING` - Planetary modification equipment
- `SHIELD-MODULES` - Defensive and protective systems
- `RESEARCH-DATA` - Scientific data and analysis tools

### Time Constraints
- **Minimum Mission Duration**: 30 days (2,592,000 seconds)
- **Maximum Mission Duration**: 365 days (31,536,000 seconds)
- **Allocation Ratio Range**: 1-100 units

## Core Functions

### Public Functions

#### `establish-colony`
```clarity
(establish-colony (mission-commander principal))
```
Establishes a new space colony with a designated mission commander.

**Parameters:**
- `mission-commander`: Principal address of the assigned commander (cannot be colony governor)

**Returns:** `(response bool uint)`

---

#### `assign-colonist`
```clarity
(assign-colonist (colonist principal) (allocation uint) (resource string-ascii) (log optional))
```
Assigns a colonist to a colony with resource allocation.

**Parameters:**
- `colonist`: Principal address of the colonist
- `allocation`: Resource allocation amount (1-100)
- `resource`: Resource type from valid list
- `log`: Optional mission log entry (max 256 UTF-8 characters)

**Returns:** `(response bool uint)`

---

#### `submit-earth-report`
```clarity
(submit-earth-report (optional-rotation optional))
```
Submits an Earth contact report with optional rotation period update.

**Parameters:**
- `optional-rotation`: Optional mission rotation period in seconds

**Returns:** `(response bool uint)`

---

#### `execute-succession-protocol`
```clarity
(execute-succession-protocol (colony-governor principal))
```
Executes the emergency succession protocol (commander-only function).

**Parameters:**
- `colony-governor`: Principal address of the colony governor

**Returns:** `(response bool uint)`

**Requirements:**
- Must be called by designated mission commander
- Colony must be active (active = true)
- Protocol must not be already activated
- Must exceed communication timeout period
- Colony must have allocated resources

---

#### `deactivate-colony`
```clarity
(deactivate-colony)
```
Safely deactivates a colony (governor-only function).

**Returns:** `(response bool uint)`

---

#### `update-mission-commander`
```clarity
(update-mission-commander (new-commander principal))
```
Updates the designated mission commander for a colony.

**Parameters:**
- `new-commander`: Principal address of the new commander

**Returns:** `(response bool uint)`

### Read-Only Functions

#### `get-colony`
Returns colony details for a given governor.

#### `get-colonist`
Returns colonist details for a specific colony member.

#### `is-colony-active`
Checks if a colony is currently operational.

#### `get-governor-metrics`
Returns communication metrics for a colony governor.

#### `get-valid-resource-types`
Returns the list of supported resource types.

## Data Structures

### Colony Data
```clarity
{
    active: bool,                    // Colony operational status
    mission-commander: principal,    // Designated commander address
    last-protocol-check: uint,       // Last protocol validation block
    protocol-activated: bool,        // Emergency protocol status
    total-allocations: uint          // Total allocated resources
}
```

### Colonist Data
```clarity
{
    resource-allocation: uint,       // Allocated resource amount
    resource-type: string-ascii,     // Resource category
    mission-log: optional-string     // Mission log entry
}
```

### Governor Metrics
```clarity
{
    last-earth-contact: uint,        // Last Earth communication block
    mission-rotation: uint           // Check-in frequency (seconds)
}
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-ACCESS-DENIED | Unauthorized access attempt |
| 101 | ERR-COLONY-ALREADY-ESTABLISHED | Colony already exists |
| 102 | ERR-COLONY-NOT-FOUND | Colony does not exist |
| 103 | ERR-INVALID-COLONIST | Invalid colonist assignment |
| 104 | ERR-PROTOCOL-ACTIVATED | Emergency protocol active |
| 105 | ERR-INSUFFICIENT-RESOURCES | Inadequate resource allocation |
| 106 | ERR-INVALID-MISSION-DURATION | Invalid time duration |
| 107 | ERR-ZERO-ALLOCATION | Invalid allocation amount |
| 108 | ERR-INVALID-COMMANDER | Invalid commander assignment |
| 109 | ERR-INVALID-RESOURCE-TYPE | Unsupported resource category |
| 110 | ERR-INVALID-MISSION-LOG | Invalid log entry |
| 111 | ERR-INVALID-ALLOCATION-RATIO | Allocation exceeds limits |

## Usage Examples

### Establishing a Colony
```clarity
;; Establish colony with commander
(contract-call? .stellaris establish-colony 'SP2COMMANDER123...)

;; Assign colonists with resources
(contract-call? .stellaris assign-colonist 
    'SP3COLONIST1... 
    u25 
    "FUSION-CORES" 
    (some u"Sol 1: Colony systems online"))

;; Submit Earth contact report
(contract-call? .stellaris submit-earth-report (some u2592000))
```

### Emergency Protocol
```clarity
;; Commander executes succession protocol after timeout
(contract-call? .stellaris execute-succession-protocol 'SP1GOVERNOR123...)
```

### Query Functions
```clarity
;; Check colony status
(contract-call? .stellaris is-colony-active 'SP1GOVERNOR123...)

;; Get colonist details
(contract-call? .stellaris get-colonist 'SP1GOVERNOR123... 'SP3COLONIST1...)
```

## Security Considerations

### Access Control
- **Governor-only functions**: Most colony management requires governor authentication
- **Commander-only functions**: Emergency protocols restricted to designated commanders
- **Immutable assignments**: Prevents unauthorized resource reallocation during active missions

### Validation & Sanitization
- **Input sanitization**: All user inputs are validated and sanitized
- **Range checking**: Numerical values are constrained to safe operational ranges
- **Type validation**: Resource types must match predefined categories
- **Length limits**: String inputs are bounded to prevent data overflow

### Emergency Safeguards
- **Timeout monitoring**: Automatic succession activation after Earth communication loss
- **Resource protection**: Prevents protocol manipulation when resources are allocated
- **State consistency**: Protocol state changes are atomic and validated

## Deployment

### Prerequisites
- Stacks blockchain node
- Clarity development environment
- Sufficient STX tokens for contract deployment

### Deployment Steps
1. Compile the Clarity contract
2. Deploy to Stacks testnet for testing
3. Validate all functions with test scenarios
4. Deploy to Stacks mainnet
5. Verify contract deployment and initialization

### Configuration
- Set appropriate `minimum-mission-rotation` for mission type
- Configure `space-command` address for emergency contacts
- Validate resource type constants match mission requirements

## Operational Scenarios

### Normal Operations
1. **Colony Establishment**: Governor establishes colony with designated commander
2. **Resource Assignment**: Colonists are assigned with specific resource allocations
3. **Regular Check-ins**: Governor maintains Earth contact within rotation periods
4. **Resource Management**: Dynamic allocation adjustments as mission evolves

### Emergency Scenarios
1. **Communication Loss**: Extended silence triggers timeout monitoring
2. **Automatic Activation**: Commander can execute succession protocol
3. **Resource Redistribution**: Emergency protocols may trigger resource reallocation
4. **Mission Continuity**: Colony operations continue under emergency parameters

## Integration Examples

### Colony Monitoring Dashboard
```javascript
// Check colony status
const colonyStatus = await stacksNetwork.callReadOnlyFunction({
  contractAddress: 'SP1...',
  contractName: 'stellaris',
  functionName: 'is-colony-active',
  functionArgs: [principalCV(governorAddress)]
});
```

### Resource Allocation System
```javascript
// Assign colonist with resources
const assignResult = await stacksNetwork.callContractFunction({
  contractAddress: 'SP1...',
  contractName: 'stellaris',
  functionName: 'assign-colonist',
  functionArgs: [
    principalCV(colonistAddress),
    uintCV(25),
    stringAsciiCV('FUSION-CORES'),
    someCV(stringUtf8CV('Mission log entry'))
  ]
});
```

## Best Practices

### Colony Management
- **Regular Communication**: Maintain consistent Earth contact schedules
- **Resource Optimization**: Efficiently allocate resources based on mission needs
- **Documentation**: Keep detailed mission logs for operational continuity
- **Redundancy**: Implement backup communication and resource systems

### Security Operations
- **Access Control**: Strictly manage governor and commander privileges
- **Monitoring**: Continuously monitor colony status and communication patterns
- **Protocol Testing**: Regularly test emergency succession protocols
- **Audit Trail**: Maintain comprehensive logs of all protocol activities

## Contributing

Contributions to the Stellaris protocol are welcome. Please ensure all contributions include:
- Comprehensive testing for space-critical operations
- Security analysis for interplanetary scenarios
- Documentation updates reflecting space operational requirements
- Performance optimization for resource-constrained environments
