# Schéma d'architecture final (à coller dans https://mermaid.live puis exporter en PNG pour les slides)

```mermaid
flowchart LR
  U[Utilisateurs<br/>navigateur] -->|HTTP 80| ALB
  Dev[Développeur] -->|git push| GH[GitHub<br/>universite-app]
  GH -->|GitHub Actions<br/>build, push, deploy, loadtest| ECR[(Amazon ECR<br/>image Docker)]
  subgraph AWS["AWS us-east-1 - VPC"]
    subgraph PUB["Subnets publics (2 AZ)"]
      ALB[Application<br/>Load Balancer]
    end
    subgraph APP["Subnets app (2 AZ)"]
      ASG["Auto Scaling Group / service ECS<br/>min 2 - max 4<br/>conteneurs Node.js"]
    end
    subgraph PRIV["Subnets privés BDD (2 AZ)"]
      RDS[(Amazon RDS MySQL<br/>base STUDENTS)]
    end
    ALB --> ASG
    ASG -->|3306, SG app uniquement| RDS
    SM[Secrets Manager<br/>Mydbsecret] -.->|lu via LabRole| ASG
    CW[CloudWatch<br/>dashboard + alarmes + logs] -.-> ASG
    CW -.-> ALB
    CW -.-> RDS
  end
  ECR -->|pull image| ASG
```

## Lecture Well-Architected (une ligne par pilier, pour l'oral)
- **Sécurité** : BDD en subnet privé, port 3306 ouvert seulement au SG de l'app, aucun mot de passe dans le code (Secrets Manager), clés AWS dans GitHub Secrets.
- **Fiabilité / HA** : ALB + ASG multi-AZ (min 2), health checks, RDS géré.
- **Performance** : montée en charge automatique prouvée par le loadtest (Script-2).
- **Coût** : petites instances, ASG qui redescend à 2, conteneurs.
- **Excellence opérationnelle** : tout en Terraform (IaC), CI/CD automatique, CloudWatch.
