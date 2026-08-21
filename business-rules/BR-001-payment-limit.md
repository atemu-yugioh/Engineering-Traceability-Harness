---
id: BR-001
type: business-rule
title: Payment must not exceed outstanding balance
status: draft

owner: team:payments

scope:
  applies_to:
    - payment
  excludes: []

relations: {}

provenance:
  requested_by:
    - team:finance
  rationale: >
    Prevent overpayment and reconciliation inconsistencies.

tags:
  - payment
  - accounting
---

# Rule

A payment amount must not exceed the current outstanding payable balance.

# Examples

## Valid

An invoice has an outstanding payable balance of 100 USD and the submitted payment is 100 USD.

## Invalid

An invoice has an outstanding payable balance of 100 USD and the submitted payment is 100.01 USD.

# Exceptions

None.

# Notes

The outstanding payable balance is the authoritative balance at the time the payment is accepted.
