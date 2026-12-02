# PulseDesk → TicketDesk: external resources to update

The code, configs, manifests, Jenkinsfiles, docs and folder names were all
renamed. The items below live **outside the repository** (AWS, MySQL, Kafka,
GitHub, Jenkins, SonarQube) and must be updated by hand before the next deploy.

Suggested order: 1 → 2 → 3 → 4 → 5, then redeploy, then 9 (cleanup).

---

## 1. AWS Secrets Manager — rename JSON keys (pods will not start otherwise)

Secrets: `backend-dev`, `backend-uat`, `backend-prod` (secret names are unchanged).

| Old key                             | New key                              |
| ----------------------------------- | ------------------------------------ |
| `PULSEDESK_DB_URL`                  | `TICKETDESK_DB_URL`                  |
| `PULSEDESK_DB_USERNAME`             | `TICKETDESK_DB_USERNAME`             |
| `PULSEDESK_DB_PASSWORD`             | `TICKETDESK_DB_PASSWORD`             |
| `PULSEDESK_KAFKA_BOOTSTRAP_SERVERS` | `TICKETDESK_KAFKA_BOOTSTRAP_SERVERS` |

Also change the database name inside the DB URL value:
`jdbc:mysql://<host>:3306/pulsedesk` → `jdbc:mysql://<host>:3306/ticketdesk`

Any locally exported shell variables (`PULSEDESK_*`) must be renamed too, plus the
optional `TICKETDESK_SERVER_PORT`, `TICKETDESK_BASE_URL`, `TICKETDESK_ASSIGNMENT_GROUP_ID`.

## 2. MySQL — database name `pulsedesk` → `ticketdesk`

MySQL cannot rename a database directly. Either:

```sql
CREATE DATABASE ticketdesk;
-- repeat for every table:
RENAME TABLE pulsedesk.<table> TO ticketdesk.<table>;
DROP DATABASE pulsedesk;
```

or `mysqldump pulsedesk > dump.sql` and import into a new `ticketdesk` database.
Re-check user grants (`GRANT ... ON ticketdesk.* TO ...`).

The SQL scripts referenced in the README are git-ignored and were not in this folder:
rename them yourself → `ticketdesk-dbschema.sql`, `ticketdesk-seed-users.sql`,
`ticketdesk-complete-schema.sql`, `ticketdesk-schema-migration-v2.sql`
(and any `pulsedesk` DB name / text inside them).

## 3. Kafka — new topics and consumer group

| Old                                       | New                                  |
| ----------------------------------------- | ------------------------------------ |
| `pulsedesk.ticket-events`                 | `ticketdesk.ticket-events`           |
| `pulsedesk.asset-events`                  | `ticketdesk.asset-events`            |
| `pulsedesk.ticket-events-dlt`             | `ticketdesk.ticket-events-dlt`       |
| group `pulsedesk-ticket-assignment-group` | `ticketdesk-ticket-assignment-group` |

The producer's `NewTopic` beans create the new topics on startup. Unconsumed
messages on the old topics are **not** migrated — drain them first if needed.
Delete the old topics afterwards (`kafka-topics.sh --delete --topic pulsedesk...`).

## 4. Container images (ECR)

Jenkins `IMAGE_NAME` defaults now point to new ECR repositories — create them:

- `ticketdesk` (was `pulsedesk`)
- `ticketdesk-assignment-service` (was `pulsedesk-assignment-service`)

## 5. DNS, certificate, ALB

- API host `api-pulsedesk.vishalpalla.com` → `api-ticketdesk.vishalpalla.com`
  (used in `k8s/ingress.yaml`, assignment-service properties, UI Jenkinsfile, `.env.development`).
- ACM certificate in `ingress.yaml`
  (`arn:aws:acm:us-east-2:678745734823:certificate/f16753fa-...`) must cover the new
  hostname — request/validate a new cert (or a `*.vishalpalla.com` wildcard) and
  update the ARN in `ticketdesk/ticketdesk/k8s/ingress.yaml`.
- The ingress `alb.ingress.kubernetes.io/group.name` changed `pulsedesk` → `ticketdesk`,
  so the controller will create a **new ALB** with a new DNS name. Point the new
  Route 53 / DNS record at it.
- `api-dev/api-uat/api.pulsedeskapp.com` → `*.ticketdeskapp.com` in the `.env.*` files
  and README (only if you actually own/use these domains).

## 6. S3 frontend buckets (cannot be renamed — create new)

`pulsedesk-frontend-dev|uat|prod` → `ticketdesk-frontend-dev|uat|prod`.
Recreate static-website / CloudFront / bucket policy settings, then delete old buckets.

## 7. EC2 instance running the secret-updater script

New instances get the new names from `SECRET_MANAGER_EC2_USER_DATA.sh`. On an
**existing** instance the old ones remain: `/opt/pulsedesk/` and
`pulsedesk-secret-update.service` — re-run the new user data or rename by hand.

## 8. GitHub, Jenkins, SonarQube

- GitHub repo `vishalkumar392392/pulsedesk` → `ticketdesk` (UI Jenkinsfile clones the new URL).
- Jenkins jobs: folder paths changed — `pulse-ui` → `ticketdesk-ui`,
  `pulsedesk` → `ticketdesk`, `pulsedesk-assignment-service` → `ticketdesk-assignment-service`.
  Update each job's "Script Path" and rename jobs if desired.
- SonarQube project keys: `pulsedesk-ui` → `ticketdesk-ui`,
  `pulsedesk-backend` → `ticketdesk-backend`, `pulsedesk-consumer` → `ticketdesk-consumer`
  (new projects are created; rename the old ones in Sonar to keep history).

## 9. Kubernetes cleanup (after the renamed apps are deployed)

New resources are named `ticketdesk`, `ticketdesk-service`,
`ticketdesk-assignment-service`. The old ones are not removed automatically:

```bash
for ns in dev uat prod; do
  kubectl delete ingress pulsedesk -n $ns --ignore-not-found
  kubectl delete service pulsedesk-service -n $ns --ignore-not-found
  kubectl delete deployment pulsedesk pulsedesk-assignment-service -n $ns --ignore-not-found
done
```

Deleting the old ingress removes the old ALB. Terraform itself needs no AWS
change — its resources were already named `backend-*`.

## Not changed

- `Deployment-Screenshots/` and images (`image-1.png`, `ticketdesk-ui/src/assets/hero.png`,
  `ticketdesk-ui/b5baf9…png`) — if they show "PulseDesk", recreate them.
- `terraform-eks/tfplan` — a stale saved plan (binary). Delete it and re-run `terraform plan`.
- `dotSpinnerPulse` in `index.css` — a CSS animation name, not the product name.
