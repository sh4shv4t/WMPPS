# COCOMO Cost Estimation
## Wildlife Monitoring and Poaching Prevention System (WMPPS)

**Date**: October 7, 2025  
**Model**: COCOMO II (Constructive Cost Model)

---

## 1. Project Overview

### 1.1 System Classification

**Project Type**: Organic (familiar technologies, small team)  
**Development Mode**: Embedded (tight constraints, real-time requirements)

### 1.2 Size Estimation

| Component | Estimated KLOC |
|-----------|----------------|
| Backend (Python) | 8 KLOC |
| Frontend (React) | 6 KLOC |
| Database Scripts | 1 KLOC |
| Testing Code | 3 KLOC |
| Documentation | 2 KLOC equivalent |
| **Total** | **20 KLOC** |

---

## 2. Basic COCOMO Model

### 2.1 Effort Calculation

**Formula**: Effort = a × (KLOC)^b

For **Organic Mode**:
- a = 2.4
- b = 1.05

**Calculation**:
```
Effort = 2.4 × (20)^1.05
Effort = 2.4 × 22.05
Effort = 52.9 Person-Months
```

### 2.2 Development Time

**Formula**: TDEV = c × (Effort)^d

For **Organic Mode**:
- c = 2.5
- d = 0.38

**Calculation**:
```
TDEV = 2.5 × (52.9)^0.38
TDEV = 2.5 × 4.78
TDEV = 11.95 months ≈ 12 months
```

### 2.3 Average Team Size

```
Average Team Size = Effort / TDEV
Average Team Size = 52.9 / 12
Average Team Size = 4.4 ≈ 5 persons
```

---

## 3. Intermediate COCOMO

### 3.1 Cost Drivers

| Factor | Rating | Multiplier |
|--------|--------|------------|
| **Product Attributes** | | |
| Required Reliability (RELY) | High | 1.15 |
| Database Size (DATA) | High | 1.08 |
| Product Complexity (CPLX) | Nominal | 1.00 |
| **Hardware Attributes** | | |
| Execution Time Constraint (TIME) | Nominal | 1.00 |
| Main Storage Constraint (STOR) | Nominal | 1.00 |
| Virtual Machine Volatility (VIRT) | Low | 0.87 |
| **Personnel Attributes** | | |
| Analyst Capability (ACAP) | High | 0.86 |
| Programmer Capability (PCAP) | High | 0.86 |
| Applications Experience (AEXP) | Nominal | 1.00 |
| Virtual Machine Experience (VEXP) | Nominal | 1.00 |
| Programming Language Experience (LEXP) | High | 0.95 |
| **Project Attributes** | | |
| Modern Programming Practices (MODP) | High | 0.91 |
| Software Tools (TOOL) | High | 0.91 |
| Schedule Constraint (SCED) | Nominal | 1.00 |

### 3.2 Effort Adjustment Factor (EAF)

```
EAF = 1.15 × 1.08 × 1.00 × 1.00 × 1.00 × 0.87 × 0.86 × 0.86 × 1.00 × 1.00 × 0.95 × 0.91 × 0.91 × 1.00
EAF = 0.68
```

### 3.3 Adjusted Effort

```
Adjusted Effort = Basic Effort × EAF
Adjusted Effort = 52.9 × 0.68
Adjusted Effort = 35.97 Person-Months ≈ 36 Person-Months
```

### 3.4 Adjusted Development Time

```
Adjusted TDEV = 2.5 × (35.97)^0.38
Adjusted TDEV = 2.5 × 4.26
Adjusted TDEV = 10.65 months ≈ 11 months
```

### 3.5 Adjusted Team Size

```
Adjusted Team Size = 35.97 / 10.65
Adjusted Team Size = 3.38 ≈ 4 persons
```

---

## 4. Detailed Phase Distribution

### 4.1 Effort Distribution by Phase

| Phase | Percentage | Effort (PM) | Duration (Months) |
|-------|------------|-------------|-------------------|
| Requirements Analysis | 10% | 3.6 | 1.1 |
| Design | 20% | 7.2 | 2.1 |
| Implementation | 40% | 14.4 | 4.3 |
| Testing | 20% | 7.2 | 2.1 |
| Deployment & Training | 10% | 3.6 | 1.1 |
| **Total** | **100%** | **36.0** | **10.7** |

### 4.2 Activity Distribution

| Activity | Effort (%) | Person-Months |
|----------|------------|---------------|
| Analysis | 8% | 2.9 |
| Design | 18% | 6.5 |
| Coding | 32% | 11.5 |
| Unit Testing | 12% | 4.3 |
| Integration Testing | 10% | 3.6 |
| System Testing | 10% | 3.6 |
| Documentation | 6% | 2.2 |
| Project Management | 4% | 1.4 |

---

## 5. Cost Estimation

### 5.1 Labor Cost

**Assumptions**:
- Average developer salary: $80,000/year
- Cost per person-month: $80,000 / 12 = $6,667

**Calculation**:
```
Total Labor Cost = Effort × Cost per PM
Total Labor Cost = 36 × $6,667
Total Labor Cost = $240,012 ≈ $240,000
```

### 5.2 Other Costs

| Cost Category | Amount |
|---------------|--------|
| Hardware & Infrastructure | $15,000 |
| Software Licenses | $10,000 |
| Cloud Services (1 year) | $12,000 |
| Training | $8,000 |
| Contingency (15%) | $42,750 |
| **Total Other Costs** | **$87,750** |

### 5.3 Total Project Cost

```
Total Cost = Labor Cost + Other Costs
Total Cost = $240,000 + $87,750
Total Cost = $327,750
```

---

## 6. Resource Planning

### 6.1 Team Composition

| Role | Number | Duration (Months) | Cost |
|------|--------|-------------------|------|
| Project Manager | 1 | 11 | $73,333 |
| Backend Developer | 2 | 9 | $120,000 |
| Frontend Developer | 1 | 8 | $53,333 |
| QA Engineer | 1 | 6 | $40,000 |
| DevOps Engineer | 0.5 | 4 | $13,333 |
| **Total** | **5.5** | | **$300,000** |

### 6.2 Timeline

```
Month 1-2:   Requirements & Design
Month 3-7:   Implementation
Month 8-9:   Testing
Month 10-11: Deployment & Training
```

---

## 7. Risk Contingency

### 7.1 Contingency Buffer

- **Schedule Contingency**: 15% (1.5 months)
- **Cost Contingency**: 15% ($42,750)
- **Effort Contingency**: 10% (3.6 PM)

### 7.2 Total with Contingency

| Metric | Baseline | With Contingency |
|--------|----------|------------------|
| Duration | 11 months | 12.5 months |
| Effort | 36 PM | 39.6 PM |
| Cost | $327,750 | $377,113 |

---

## 8. Productivity Metrics

### 8.1 Key Metrics

```
Productivity = KLOC / Effort
Productivity = 20 / 36
Productivity = 0.56 KLOC per Person-Month
```

```
Cost per LOC = Total Cost / LOC
Cost per LOC = $327,750 / 20,000
Cost per LOC = $16.39 per LOC
```

### 8.2 Industry Comparison

| Metric | WMPPS | Industry Average |
|--------|-------|------------------|
| Productivity (KLOC/PM) | 0.56 | 0.40-0.60 |
| Cost per LOC | $16.39 | $15-$25 |
| Team Size | 4 | 3-6 |
| Duration (months) | 11 | 10-15 |

**Analysis**: Project estimates are within industry norms for similar systems.

---

## 9. Assumptions & Constraints

### 9.1 Assumptions

1. Team has experience with Python and React
2. Stable requirements (minimal changes)
3. Access to necessary hardware/tools
4. No major technical blockers
5. Team availability as planned

### 9.2 Constraints

1. Fixed budget of $400,000
2. Must complete within 12 months
3. Team size limited to 5-6 people
4. Must use open-source technologies
5. Compliance with data protection regulations

---

## 10. Conclusion

### 10.1 Summary

- **Estimated Effort**: 36 Person-Months
- **Estimated Duration**: 11 months
- **Team Size**: 4 persons
- **Total Cost**: $327,750

### 10.2 Recommendations

1. **Adopt Agile**: Use 2-week sprints for flexibility
2. **Early Testing**: Start testing from sprint 1
3. **Continuous Integration**: Automate builds and tests
4. **Risk Management**: Monitor and mitigate risks weekly
5. **Stakeholder Engagement**: Regular demos and feedback

---

**End of COCOMO Estimation**

