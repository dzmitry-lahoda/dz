# Shared skills from nix-mac at 5a8802e136283e80b36478bf30d12316eacc1a22.
{ inputs }:
let
  writing = {
    eli5 = { from = "eli5"; path = "skills/eli5"; };
    asd-ste100-skill = { from = "asd-ste100-skill"; path = "."; };
    i-have-adhd = { from = "i-have-adhd"; path = "skills/i-have-adhd"; };
    caveman = { from = "caveman"; path = "skills/caveman"; };
 
  };
  runtimeTests = {
    mutation-testing = { from = "trailofbits-skills"; path = "plugins/mutation-testing/skills/mutation-testing"; };
    genotoxic = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/genotoxic"; };
    vector-forge = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/vector-forge"; };
    property-based-testing = { from = "trailofbits-skills"; path = "plugins/property-based-testing/skills/property-based-testing"; };
 
  };
  dba = {
    database-migrations-sql-migrations = { from = "agentic-awesome-skills"; path = "skills/database-migrations-sql-migrations"; };
    dba-review = { from = "dba-review"; path = "."; };
    sql-code-review = { from = "awesome-copilot"; path = "skills/sql-code-review"; };
    sql-optimization-patterns = { from = "wshobson-agents"; path = "plugins/developer-essentials/skills/sql-optimization-patterns"; };
  };
  dbqsql = {
    postgresql = { from = "agentic-awesome-skills"; path = "skills/postgresql"; };
    postgresql-code-review = { from = "awesome-copilot"; path = "skills/postgresql-code-review"; };
    postgresql-optimization = { from = "awesome-copilot"; path = "skills/postgresql-optimization"; };
  };
  operational = {
    review-lifecycle = { from = "tomzx-agents"; path = "skills/review-lifecycle"; };
    modern-python = { from = "trailofbits-skills"; path = "plugins/modern-python/skills/modern-python"; };
    openai-gh-fix-ci = { from = "trailofbits-skills-curated"; path = "plugins/openai-gh-fix-ci/skills/openai-gh-fix-ci"; };
    planning-with-files = { from = "trailofbits-skills-curated"; path = "plugins/planning-with-files/skills/planning-with-files"; };
  };
  agentic = {
    fp-check = { from = "trailofbits-skills"; path = "plugins/fp-check/skills/fp-check"; };
    second-opinion = { from = "trailofbits-skills"; path = "plugins/second-opinion/skills/second-opinion"; };
  };
  modelling = {
    model-improvement = { from = "local"; path = "modelling/model-improvement"; };
    protocol-formal-modelling = { from = "local"; path = "modelling/protocol-formal-modelling"; };
    veil-state-modelling = { from = "local"; path = "modelling/veil-state-modelling"; };
    verifpal-aaa-modelling = { from = "local"; path = "modelling/verifpal-aaa-modelling"; };
    tla-to-veil = { from = "tla-to-veil"; path = "."; };
  };
in
{
  sources = {
    agentic-awesome-skills.path = inputs.agentic-awesome-skills;
    asd-ste100-skill.path = inputs.asd-ste100-skill;
    awesome-copilot.path = inputs.awesome-copilot;
    caveman.path = inputs.caveman;
    cloudflare-security-audit.path = inputs.cloudflare-security-audit;
    dba-review.path = inputs.dba-review;
    eli5.path = inputs.eli5;
    i-have-adhd.path = inputs.i-have-adhd;
    local.path = ../skills;
    luckys-agent-skills.path = inputs.luckys-agent-skills;
    luckys-rest-api.path = inputs.luckys-rest-api;
    tla-to-veil = { path = inputs.tla-to-veil; subdir = ".agents/skills/tla-to-veil"; };
    tomzx-agents.path = inputs.tomzx-agents;
    trailofbits-skills.path = inputs.trailofbits-skills;
    trailofbits-skills-curated.path = inputs.trailofbits-skills-curated;
    wshobson-agents.path = inputs.wshobson-agents;
  };
  skills = writing // runtimeTests // dba // dbqsql // operational // agentic // modelling // {
    audit-augmentation = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/audit-augmentation"; };
    audit-context-building = { from = "trailofbits-skills"; path = "plugins/audit-context-building/skills/audit-context-building"; };
    code-improver = { from = "trailofbits-skills"; path = "plugins/code-improver/skills/code-improver"; };
    crypto-protocol-diagram = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/crypto-protocol-diagram"; };
    diagramming-code = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/diagramming-code"; };
    differential-review = { from = "trailofbits-skills"; path = "plugins/differential-review/skills/differential-review"; };
    dimensional-analysis = { from = "trailofbits-skills"; path = "plugins/dimensional-analysis/skills/dimensional-analysis"; };
    fp-best-practices = { from = "luckys-agent-skills"; path = "skills/fp-best-practices"; };
    graph-evolution = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/graph-evolution"; };
    guidelines-advisor = { from = "trailofbits-skills"; path = "plugins/building-secure-contracts/skills/guidelines-advisor"; };    
    mermaid-to-proverif = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/mermaid-to-proverif"; };
    rest-api-best-practices = { from = "luckys-rest-api"; path = "skills/rest-api-best-practices"; };
    rust-review = { from = "trailofbits-skills"; path = "plugins/rust-review/skills/rust-review"; };
    security-audit = { from = "cloudflare-security-audit"; path = "skills/security-audit"; };
    slicing-code-context = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/slicing-code-context"; };
    spec-to-code-compliance = { from = "trailofbits-skills"; path = "plugins/spec-to-code-compliance/skills/spec-to-code-compliance"; };
    supply-chain-risk-auditor = { from = "trailofbits-skills"; path = "plugins/supply-chain-risk-auditor/skills/supply-chain-risk-auditor"; };
    trailmark = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/trailmark"; };
    trailmark-finding-triage = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/trailmark-finding-triage"; };
    trailmark-review-gate = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/trailmark-review-gate"; };
    trailmark-structural = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/trailmark-structural"; };
    trailmark-summary = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/trailmark-summary"; };
    trailmark-variant-neighborhood = { from = "trailofbits-skills"; path = "plugins/trailmark/skills/trailmark-variant-neighborhood"; };
  };
}
