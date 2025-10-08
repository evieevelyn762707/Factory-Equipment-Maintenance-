# Factory Equipment Maintenance System

A comprehensive Clarity smart contract for predictive maintenance scheduling and industrial equipment management on Stacks blockchain.

## Features

- **Factory Management** - Register and manage industrial facilities
- **Equipment Tracking** - Monitor machines with detailed specifications and health scores
- **Sensor Integration** - Record real-time equipment readings with anomaly detection
- **Predictive Analytics** - AI-driven failure probability analysis and maintenance recommendations
- **Maintenance Scheduling** - Plan preventive, predictive, corrective, and emergency maintenance
- **Technician Management** - Certified professionals with ratings and specializations
- **Alert System** - Automated alerts for anomalies, critical conditions, and overdue maintenance
- **Performance Metrics** - Track uptime, reliability, and equipment efficiency

## Quick Start

### Register a Factory
```clarity
(contract-call? .stx-factory-equipment register-factory 
  u"Tesla Gigafactory" u"Austin, TX" u"Automotive")
```

### Add Equipment
```clarity
(contract-call? .stx-factory-equipment add-equipment
  u1 u"Hydraulic Press" u"press" u"Schuler" 
  "HP5000" "SN123456" "critical" u"Production Floor A" "metadata-hash")
```

### Record Sensor Data
```clarity
(contract-call? .stx-factory-equipment record-sensor-reading
  u1 u450 u75 u1200 u70 u15000 u1500)
```

### Schedule Maintenance
```clarity
(contract-call? .stx-factory-equipment schedule-maintenance
  u1 "predictive" "high" u5000 u100 u50000 
  (list u"bearing" u"seal") (some u"Replace worn components"))
```

## Key Functions

| Function | Description |
|----------|-------------|
| `register-factory` | Create new factory profile |
| `register-technician` | Onboard maintenance technicians |
| `add-equipment` | Add machines to factory inventory |
| `record-sensor-reading` | Log equipment sensor data |
| `create-predictive-analysis` | Generate failure predictions |
| `schedule-maintenance` | Plan maintenance work |
| `assign-technician` | Assign jobs to technicians |
| `complete-maintenance` | Record completed work |

## License

MIT