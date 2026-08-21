---
id: BR-PAYMENT-001
type: business-rule
---
---
id: UC-PAYMENT-001
type: use-case
relations:
  satisfies: [BR-PAYMENT-001]
---
---
id: AC-PAYMENT-001
type: acceptance-criterion
use_case_id: UC-PAYMENT-001
---
---
id: AC-PAYMENT-002
type: acceptance-criterion
use_case_id: UC-PAYMENT-001
---
---
id: TC-001
type: test-case
acceptance_criteria: [AC-PAYMENT-001, AC-PAYMENT-002]
---
