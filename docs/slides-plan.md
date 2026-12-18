# Structure des slides (~12 slides, 10-15 min)
1. Titre : application dossiers étudiants sur AWS, équipe (Ayoub, Aymen, Arafat)
2. Le besoin et le barème (POC → archi scalable, sécurisée, automatisée)
3. Organisation : 2 repos (universite-infra / universite-app), qui fait quoi
4. Phase 1 POC : VPC + EC2 + MySQL local (capture app) — Ayoub/Aymen
5. Phase 2 Découplage : RDS privé + Secrets Manager (Script-1) + migration mysqldump — captures
6. Phase 3 HA : ALB + ASG + preuve loadtest (graph CPU + nouvelles EC2) — Arafat
7. Phase 4 Docker + ECR — Aymen
8. Phase 5 CI/CD GitHub Actions : schéma des 4 jobs + capture pipeline vert — Arafat
9. Phase 6 ECS : task definition, service derrière l'ALB
10. Phase 7 Améliorations : authentification (Aymen) + CloudWatch dashboard/alarmes (Arafat)
11. Schéma d'architecture final + 5 piliers Well-Architected
12. Difficultés (Learner Lab : IAM limité, identifiants temporaires) / pistes / démo live
