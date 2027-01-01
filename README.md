# Olist Fulfillment Monitor
An SAP ABAP Cloud application for monitoring e-commerce orders, delivery performance, payment discrepancies and customer satisfaction.

Inspired by the Brazilian Olist e-commerce dataset, this portforlio project demonstrates the development of an SAP business application from relational data modelling to SAP Fiori Elements. 

## Applications
The project consists of four SAP Fiori Elements applications.

| Application | Functionality |
| --- | --- |
| Order Monitoring | Track orders, delivery delays and payment discrepancies |
| Follow-up Management | Create, prioritise and resolve operational issues |
| Seller Performance | Analyse seller revenue, freight costs and sales volumes |
| Review Analytics | Evaluate customer satisfaction and review distributions |

## Application Preview

![Order Monitoring](docs/images/order-monitoring.png)

[View all application screenshots](docs/screenshots.md)

## Technology Stack
- **ABAP CLOUD** - Object-oriented ABAP, ABAP SQL and Dictionary
- **CDS Views** - Data modeling, associations and KPI calculations
- **RAP** - Managed business objects, draft handling and business actions
- **SAP Fiori Elements** - List reports, object pages and UI annotations
- **ODATA V4** - Service exposure
- **ABAP Unit** - Automated business logic testing
- **abapGit** - Version control and repository integration

## Architecture
```mermaid
flowchart BT
    A[Database Tables] --> B[CDS Interface Views]
    B --> C[CDS Aggregation Views]
    B --> D[CDS Consumption Views]
    C --> D
    B --> E[RAP Business Object]
    D --> F[OData V4 Services]
    E --> F
    F --> G[SAP Fiori Elements]
```
[View the detailed data model and entity relationships](docs/data-model.md)


## Dataset
The data model is based on the 
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

Development and testing were performed using synthetic sample data.
The original dataset is not included in this repository.

## Project Status

All four Fiori applications have been deployed and tested individually in an SAP training environment.
Launchpad integration has also been configured. Final business role assignment and integrated testing was not possible due to restricted administrative access.

## Author
**Nico Riedinger**


