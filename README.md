# Energy Code Compliance

This contract handles the entire lifecycle of building energy code compliance, from initial code interpretation through final inspection sign-off. Consultants manage projects where they interpret applicable codes, document requirements, coordinate plan reviews, and track inspection progress for building owners.

Projects start with basic info—building type, applicable code version, owner details. Then consultants add specific requirements: envelope performance, HVAC efficiency, lighting power density, etc. Each requirement gets its own compliance status and links to documentation via IPFS hash. This granular tracking makes it clear exactly which code sections are satisfied and which still need work.

Plan reviews and inspections are separate workflows. Anyone can submit a plan review (useful when third-party reviewers are involved), recording findings and approval status. Inspections tie directly to projects with sequential numbering, tracking inspector, type (rough-in, final, etc.), pass/fail, and notes.

The status system lets both consultants and owners update project phases: initiated, under review, approved, construction, inspected, closed. Composite map keys for requirements and inspections keep related data grouped without nested structures. Documentation hashes provide audit trails for compliance evidence without storing docs on-chain.
