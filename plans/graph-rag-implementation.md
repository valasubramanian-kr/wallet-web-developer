# Graph RAG Implementation Plan for Cross-Repo Context Library

**Created**: 2026-06-11
**Purpose**: Implement Graph RAG (Knowledge Graph + Retrieval Augmented Generation) to enhance the `/jira-to-github` workflow with semantic cross-repo context retrieval across esperanto, hosted-payment-page, and a-team-gaia repositories.

---

## Executive Summary

Implement a **Graph RAG system** using Neo4j to build a semantic knowledge graph of our 3-repository codebase. This will replace linear file scanning with intelligent, embedding-based retrieval that understands code semantics, cross-repo dependencies, and architectural patterns.

**Key Benefits**:
- **90% token reduction** in exploration phase (3 targeted files vs 30 blind searches)
- **Cross-repo pattern recognition** (find similar implementations across all repos)
- **Dependency-aware retrieval** (understand HPP changes affect Esperanto)
- **Architectural decision memory** (learn from past successes/failures)
- **Semantic code search** (find by concept, not just keywords)

---

## Repository Architecture

```
┌─────────────────────────────────────────────────┐
│ Esperanto (Web App)                             │
│ - Frontend monorepo (40+ @kroger/ packages)     │
│ - Consumes: hosted-payment-page library         │
│ - Calls: a-team-gaia BFF APIs (by other teams)  │
└─────────────────────────────────────────────────┘
                    ↓ uses
┌─────────────────────────────────────────────────┐
│ hosted-payment-page (@kroger/hpp library)       │
│ - Payment UI components library                 │
│ - Calls: a-team-gaia wallet service APIs        │
└─────────────────────────────────────────────────┘
                    ↓ calls
┌─────────────────────────────────────────────────┐
│ a-team-gaia (BFF Layer)                         │
│ - Backend for Frontend APIs                     │
│ - Serves hosted-payment-page (wallet services)  │
│ - Also serves Esperanto (by other teams)        │
└─────────────────────────────────────────────────┘
```

**Critical Insight**: Changes in `hosted-payment-page` can cascade to Esperanto. Graph RAG must track these dependency chains for accurate impact analysis.

---

## Graph RAG Schema Design

### Entity Nodes (Code Understanding)

```cypher
// Code Structure
(:Repository {
  name: string,
  type: string,           // "monorepo" | "micro-repo"
  export: string,         // "Web App" | "library" | "BFF API"
  usedBy: string[],
  url: string
})

(:Package {
  name: string,           // "@kroger/hosted-payment-page"
  repo: string,
  path: string,
  version: string,
  dependencies: string[]
})

(:Module {
  name: string,           // "components/CardForm"
  package: string,
  path: string,
  exports: string[],
  framework: string       // "React" | "Node" | "Express"
})

(:Component {
  name: string,           // "CardForm"
  module: string,
  repo: string,
  path: string,
  type: string,           // "Form" | "Page" | "Hook" | "Utility"
  framework: string,      // "React" | "Vue"
  props: object[],
  embedding: float[],     // 1536-dim vector for semantic search
  jsdoc: string
})

(:Function {
  name: string,           // "validateCVV"
  module: string,
  repo: string,
  path: string,
  signature: string,      // "validateCVV(cvv: string): boolean"
  purpose: string,        // extracted from JSDoc
  embedding: float[]
})

(:Type {
  name: string,           // "CardFormProps"
  module: string,
  definition: string,     // TypeScript definition
  usedBy: string[]
})

(:Hook {
  name: string,           // "useCardValidation"
  module: string,
  dependencies: string[], // other hooks/context used
  embedding: float[]
})

(:API {
  endpoint: string,       // "/wallet/cards"
  method: string,         // "POST" | "GET" | "PUT" | "DELETE"
  repo: string,           // "a-team-gaia"
  handler: string,        // function name
  requestSchema: object,
  responseSchema: object,
  calledBy: string[]      // repos that call this API
})

// Semantic Concepts (extracted from code analysis)
(:Concept {
  name: string,           // "Card Validation"
  description: string,    // "Validating credit card numbers, CVV, expiry dates"
  keywords: string[],     // ["card", "validation", "luhn", "cvv", "expiry"]
  embedding: float[]
})

(:Pattern {
  name: string,           // "Redux Form Pattern"
  type: string,           // "state-management" | "validation" | "api-integration"
  description: string,
  repos: string[],        // repos where this pattern is used
  usedCount: int,         // number of implementations
  avgTestCoverage: float  // quality metric
})

(:Integration {
  name: string,           // "HPP → Gaia Wallet API"
  fromRepo: string,
  toRepo: string,
  type: string,           // "library-dependency" | "api-call" | "npm-package"
  touchpoints: string[]   // specific files/endpoints involved
})

// Documentation & Design
(:ConfluenceDoc {
  id: string,
  title: string,
  url: string,
  concepts: string[],     // linked concepts
  repos: string[],        // relevant repos
  lastUpdated: datetime,
  embedding: float[]
})

(:FigmaDesign {
  fileId: string,
  nodeName: string,
  url: string,
  affectsRepos: string[],
  components: string[]    // UI components designed
})

(:JiraIssue {
  key: string,            // "DRT-17270"
  summary: string,
  type: string,           // "Bug" | "Story" | "Task"
  affectsRepos: string[],
  concepts: string[],
  embedding: float[],
  tokensWithoutRag: int,  // metrics
  tokensWithRag: int
})

// Quality & Testing
(:TestSuite {
  path: string,
  repo: string,
  coverage: float,        // 0.0 - 1.0
  type: string,           // "unit" | "integration" | "e2e"
  lastRun: datetime
})

(:ValidationRule {
  name: string,           // "PCI DSS Card Validation"
  repos: string[],
  pattern: string,        // code pattern to follow
  enforced: boolean
})

(:ArchitecturalDecision {
  approach: string,       // "Redux Toolkit" | "Context API"
  context: string,        // "Form state management for payment flows"
  outcome: string,        // "Success" | "Refactored" | "Failed"
  repos: string[],
  testCoverage: float,
  decidedAt: datetime
})

(:Developer {
  username: string,
  expertise: string[],    // ["React", "Payment APIs", "Testing"]
  contributions: int
})
```

### Relationships (Semantic Connections)

```cypher
// Cross-Repo Dependencies
(:Package)-[:DEPENDS_ON {version: string}]->(:Package)
(:Component)-[:IMPORTS {importedAs: string}]->(:Component)
(:Component)-[:CALLS {method: string}]->(:API)
(:API)-[:IMPLEMENTED_IN]->(:Function)
(:Repository)-[:USES]->(:Repository)

// Semantic Similarity (computed via embeddings)
(:Component)-[:SIMILAR_TO {
  score: float,           // 0.0 - 1.0 cosine similarity
  reason: string          // "Both implement card form validation"
}]->(:Component)
(:Function)-[:SIMILAR_TO {score: float}]->(:Function)
(:Concept)-[:RELATED_TO {strength: float}]->(:Concept)

// Pattern Usage
(:Component)-[:IMPLEMENTS]->(:Pattern)
(:Function)-[:FOLLOWS]->(:Pattern)
(:Pattern)-[:ALTERNATIVE_TO {tradeoff: string}]->(:Pattern)

// Documentation Links
(:Component)-[:DOCUMENTED_IN]->(:ConfluenceDoc)
(:Concept)-[:EXPLAINED_IN]->(:ConfluenceDoc)
(:Component)-[:DESIGNED_AS]->(:FigmaDesign)
(:API)-[:DOCUMENTED_IN]->(:ConfluenceDoc)

// Impact & Change Propagation
(:JiraIssue)-[:AFFECTS]->(:Component)
(:JiraIssue)-[:REQUIRES_CHANGE_IN]->(:Repository)
(:Component)-[:BREAKS_IF_CHANGED]->(:Component)
(:Component)-[:USED_IN]->(:Component)  // composition hierarchy

// Testing & Validation
(:TestSuite)-[:COVERS]->(:Component)
(:TestSuite)-[:TESTS]->(:Function)
(:ValidationRule)-[:APPLIED_IN]->(:Function)

// Development History
(:Developer)-[:WORKED_ON]->(:Component)
(:JiraIssue)-[:CHOSE_APPROACH]->(:ArchitecturalDecision)
(:Component)-[:RESULTED_FROM]->(:JiraIssue)
```

---

## Graph RAG Pipeline

### Phase 1: Ingestion (Build the Graph)

#### 1.1 Static Code Analysis

**Tools**: TypeScript Compiler API, Babel Parser, tree-sitter

**Process**:
```typescript
// scripts/ingest-repo.ts
import { Project } from 'ts-morph';
import { Neo4jService } from './neo4j-service';

async function ingestRepository(repoPath: string, repoName: string) {
  const project = new Project({
    tsConfigFilePath: `${repoPath}/tsconfig.json`
  });

  const sourceFiles = project.getSourceFiles();

  for (const file of sourceFiles) {
    // Extract Components
    const components = file.getClasses()
      .concat(file.getFunctions().filter(f =>
        f.getName()?.match(/^[A-Z]/) // React components
      ));

    for (const comp of components) {
      const componentData = {
        name: comp.getName(),
        repo: repoName,
        path: file.getFilePath(),
        type: inferComponentType(comp),
        framework: 'React',
        props: extractProps(comp),
        jsdoc: comp.getJsDocs()[0]?.getDescription() || ''
      };

      await neo4j.createComponent(componentData);
    }

    // Extract Functions
    const functions = file.getFunctions();
    for (const fn of functions) {
      await neo4j.createFunction({
        name: fn.getName(),
        repo: repoName,
        path: file.getFilePath(),
        signature: fn.getSignature().getText(),
        purpose: fn.getJsDocs()[0]?.getDescription() || ''
      });
    }

    // Extract Types
    const interfaces = file.getInterfaces();
    const typeAliases = file.getTypeAliases();
    // ... similar pattern

    // Extract Import relationships
    const imports = file.getImportDeclarations();
    for (const imp of imports) {
      await neo4j.createImportRelationship({
        from: file.getFilePath(),
        to: imp.getModuleSpecifierValue()
      });
    }
  }
}
```

**Output**: Nodes created for all Components, Functions, Types, Hooks

#### 1.2 Dependency Graph Extraction

```cypher
// Parse package.json dependencies
MATCH (hppPkg:Package {name: '@kroger/hosted-payment-page', repo: 'hosted-payment-page'})
MATCH (espPkg:Package {repo: 'esperanto'})
WHERE espPkg.dependencies CONTAINS '@kroger/hosted-payment-page'
MERGE (espPkg)-[:DEPENDS_ON {version: '1.2.3'}]->(hppPkg)

// Track API calls from HPP to Gaia
MATCH (hppComp:Component {name: 'CardForm', repo: 'hosted-payment-page'})
MATCH (gaiaAPI:API {endpoint: '/wallet/cards', repo: 'a-team-gaia'})
WHERE hppComp.code CONTAINS '/wallet/cards'  // simplified
MERGE (hppComp)-[:CALLS {method: 'POST'}]->(gaiaAPI)

// Component composition (Parent uses Child)
MATCH (parent:Component {name: 'CheckoutPage', repo: 'esperanto'})
MATCH (child:Component {name: 'CardForm', repo: 'hosted-payment-page'})
WHERE parent.code CONTAINS '<CardForm'
MERGE (parent)-[:USES]->(child)
```

**Output**: Complete dependency graph showing cross-repo relationships

#### 1.3 Semantic Embedding Generation

```python
# scripts/generate-embeddings.py
from openai import OpenAI
from neo4j import GraphDatabase
import json

client = OpenAI()
driver = GraphDatabase.driver("bolt://localhost:7687", auth=("neo4j", "password"))

def generate_component_embedding(component):
    """Generate semantic embedding for a component"""
    text = f"""
    Component: {component['name']}
    Type: {component['type']}
    File: {component['path']}
    Props: {json.dumps(component['props'])}
    Purpose: {component['jsdoc']}
    Repository: {component['repo']}
    """

    response = client.embeddings.create(
        input=text.strip(),
        model="text-embedding-3-small"
    )

    return response.data[0].embedding

def process_all_components():
    with driver.session() as session:
        # Fetch all components without embeddings
        components = session.run("""
            MATCH (c:Component)
            WHERE c.embedding IS NULL
            RETURN c.name as name, c.type as type, c.path as path,
                   c.props as props, c.jsdoc as jsdoc, c.repo as repo,
                   id(c) as id
        """).data()

        for comp in components:
            embedding = generate_component_embedding(comp)

            # Store embedding back to Neo4j
            session.run("""
                MATCH (c:Component)
                WHERE id(c) = $id
                SET c.embedding = $embedding
            """, id=comp['id'], embedding=embedding)

            print(f"✓ Generated embedding for {comp['repo']}/{comp['name']}")

if __name__ == "__main__":
    process_all_components()
```

**Create Vector Index**:
```cypher
// Neo4j 5.x vector index
CREATE VECTOR INDEX componentEmbeddings IF NOT EXISTS
FOR (c:Component)
ON c.embedding
OPTIONS {
  indexConfig: {
    `vector.dimensions`: 1536,
    `vector.similarity_function`: 'cosine'
  }
}
```

**Output**: All components have 1536-dimensional embeddings for semantic search

#### 1.4 Concept Extraction

```python
# scripts/extract-concepts.py
from collections import Counter
import spacy
from neo4j import GraphDatabase

nlp = spacy.load("en_core_web_sm")
driver = GraphDatabase.driver("bolt://localhost:7687", auth=("neo4j", "password"))

def extract_concepts_from_components():
    """Extract semantic concepts from component names and JSDoc"""
    with driver.session() as session:
        components = session.run("""
            MATCH (c:Component)
            RETURN c.name as name, c.jsdoc as jsdoc, c.type as type
        """).data()

        # Extract noun phrases as concepts
        concept_counter = Counter()
        for comp in components:
            text = f"{comp['name']} {comp['jsdoc']}"
            doc = nlp(text)

            for chunk in doc.noun_chunks:
                if len(chunk.text.split()) <= 3:  # max 3 words
                    concept_counter[chunk.text.lower()] += 1

        # Create Concept nodes for frequent patterns
        for concept, count in concept_counter.most_common(50):
            if count >= 3:  # appears in 3+ components
                session.run("""
                    MERGE (c:Concept {name: $name})
                    SET c.usageCount = $count,
                        c.keywords = split(toLower($name), ' ')
                """, name=concept.title(), count=count)

                print(f"✓ Created concept: {concept} (used {count} times)")

# Manual concept curation for domain-specific concepts
CURATED_CONCEPTS = [
    {
        "name": "Card Validation",
        "description": "Validating credit card numbers using Luhn algorithm, CVV checks, expiry validation",
        "keywords": ["card", "validation", "luhn", "cvv", "expiry", "verify"]
    },
    {
        "name": "eProtect Tokenization",
        "description": "Secure credit card tokenization using Vantiv eProtect",
        "keywords": ["eprotect", "token", "tokenization", "paypageId", "vantiv"]
    },
    {
        "name": "Payment Form State",
        "description": "Managing payment form state, input validation, submission flow",
        "keywords": ["form", "payment", "state", "redux", "formik", "validation"]
    }
]

def create_curated_concepts():
    with driver.session() as session:
        for concept in CURATED_CONCEPTS:
            session.run("""
                MERGE (c:Concept {name: $name})
                SET c.description = $description,
                    c.keywords = $keywords
            """, **concept)

            # Generate embedding for concept
            embedding = generate_concept_embedding(concept)
            session.run("""
                MATCH (c:Concept {name: $name})
                SET c.embedding = $embedding
            """, name=concept['name'], embedding=embedding)
```

**Link Components to Concepts**:
```cypher
// Link components to concepts based on keyword matching
MATCH (c:Component)
MATCH (concept:Concept)
WHERE any(keyword IN concept.keywords WHERE
  toLower(c.name) CONTAINS keyword OR
  toLower(c.jsdoc) CONTAINS keyword OR
  toLower(c.path) CONTAINS keyword
)
MERGE (c)-[:IMPLEMENTS]->(concept)
```

**Output**: Concept nodes with component relationships

---

### Phase 2: Retrieval (Graph RAG Queries)

#### Query 1: Semantic Code Search

**Use Case**: Find all card validation logic across all 3 repos

```cypher
// Method 1: Vector similarity search
CALL db.index.vector.queryNodes(
  'componentEmbeddings',
  10,  // top 10 results
  $query_embedding  // embedding of "card validation logic"
)
YIELD node, score
WHERE node.repo IN ['esperanto', 'hosted-payment-page', 'a-team-gaia']
  AND score > 0.8  // high similarity threshold
RETURN
  node.name as component,
  node.repo as repo,
  node.path as path,
  node.type as type,
  score
ORDER BY score DESC

// Method 2: Concept-based search
MATCH (concept:Concept)
WHERE concept.name = 'Card Validation'
   OR any(k IN concept.keywords WHERE k IN ['card', 'validation', 'luhn'])
MATCH (c:Component)-[:IMPLEMENTS]->(concept)
RETURN
  c.name as component,
  c.repo as repo,
  c.path as path,
  concept.name as implements_concept
ORDER BY c.repo, c.name
```

**Expected Output**:
```
| component          | repo                 | path                              | score |
|--------------------|----------------------|-----------------------------------|-------|
| CardValidator      | hosted-payment-page  | src/utils/cardValidator.ts        | 0.94  |
| validateCardInput  | a-team-gaia          | src/wallet/validators.ts          | 0.89  |
| useCardValidation  | hosted-payment-page  | src/hooks/useCardValidation.ts    | 0.87  |
| CheckoutForm       | esperanto            | packages/checkout/CheckoutForm.tsx| 0.82  |
```

#### Query 2: Dependency Impact Analysis

**Use Case**: "If I change CardForm props in HPP, what breaks in Esperanto?"

```cypher
// Find all components that import/use CardForm
MATCH (hpp:Component {name: 'CardForm', repo: 'hosted-payment-page'})

// Traverse dependency graph up to 3 levels
MATCH path = (hpp)<-[:IMPORTS|USES*1..3]-(dependent)
WHERE dependent.repo IN ['esperanto', 'hosted-payment-page']

// Get unique dependents with shortest path
WITH dependent, MIN(length(path)) as depth
ORDER BY depth ASC

// Find what pages these are used in
OPTIONAL MATCH (dependent)-[:USED_IN]->(page:Component {type: 'Page'})

RETURN
  dependent.name as affected_component,
  dependent.repo as repo,
  dependent.path as path,
  depth as dependency_depth,
  COLLECT(DISTINCT page.name) as used_in_pages
ORDER BY depth ASC, affected_component
```

**Expected Output**:
```
| affected_component  | repo      | path                        | depth | used_in_pages              |
|---------------------|-----------|-----------------------------| ------|----------------------------|
| PaymentSection      | esperanto | checkout/PaymentSection.tsx | 1     | [CheckoutPage]             |
| AddPaymentMethod    | esperanto | account/AddPaymentMethod.tsx| 1     | [AccountSettingsPage]      |
| CheckoutPage        | esperanto | pages/CheckoutPage.tsx      | 2     | []                         |
```

#### Query 3: Pattern Recommendation

**Use Case**: "What's the best state management pattern for payment forms in Esperanto?"

```cypher
// Find patterns used in payment/form components
MATCH (pattern:Pattern)<-[:IMPLEMENTS]-(c:Component)
WHERE c.repo = 'esperanto'
  AND (c.type = 'Form' OR c.name CONTAINS 'Payment' OR c.name CONTAINS 'Form')

// Get quality metrics
MATCH (c)<-[:COVERS]-(t:TestSuite)

// Aggregate by pattern
WITH pattern,
     COUNT(DISTINCT c) as usage_count,
     AVG(t.coverage) as avg_coverage,
     COLLECT(c.name)[0..3] as example_components

RETURN
  pattern.name as pattern,
  pattern.type as type,
  usage_count,
  round(avg_coverage * 100) as avg_test_coverage_pct,
  example_components
ORDER BY usage_count DESC, avg_coverage DESC
```

**Expected Output**:
```
| pattern              | type                | usage_count | avg_test_coverage_pct | example_components                      |
|----------------------|---------------------|-------------|-----------------------|-----------------------------------------|
| Redux Toolkit Forms  | state-management    | 18          | 87                    | [PaymentForm, CheckoutForm, CardForm]   |
| React Hook Form      | state-management    | 5           | 92                    | [AddCardForm, EditCardForm]             |
| Formik              | state-management    | 3           | 78                    | [ContactForm]                           |
```

**Recommendation**: "Use Redux Toolkit Forms (18 existing implementations, 87% avg coverage)"

#### Query 4: Cross-Repo Documentation Retrieval

**Use Case**: "Find Confluence docs related to eProtect integration"

```cypher
// Find concept
MATCH (concept:Concept {name: 'eProtect Tokenization'})

// Get linked documentation
MATCH (concept)-[:EXPLAINED_IN]->(doc:ConfluenceDoc)

// Find components that implement this concept
MATCH (concept)<-[:IMPLEMENTS]-(c:Component)

// Find which repos are affected
WITH doc,
     COLLECT(DISTINCT c.repo) as affected_repos,
     COUNT(DISTINCT c) as component_count

RETURN
  doc.title as document,
  doc.url as confluence_url,
  affected_repos,
  component_count as implementations,
  doc.lastUpdated as last_updated
ORDER BY doc.lastUpdated DESC
```

**Expected Output**:
```
| document                    | confluence_url                | affected_repos                        | implementations |
|-----------------------------|-------------------------------|---------------------------------------|-----------------|
| eProtect Integration Guide  | https://confluence.../eprotect| [hosted-payment-page, a-team-gaia]    | 7               |
| Payment Security Best Practices | https://confluence.../security | [esperanto, hosted-payment-page]  | 12              |
```

#### Query 5: Find Similar Past JIRA Issues

**Use Case**: "Find similar issues to DRT-17270 (CVV validation bug)"

```cypher
// Get current issue embedding
MATCH (current:JiraIssue {key: 'DRT-17270'})

// Find similar issues via vector search
CALL db.index.vector.queryNodes(
  'jiraEmbeddings',
  5,
  current.embedding
)
YIELD node as similar, score
WHERE node <> current
  AND score > 0.75

// Get their implementation details
MATCH (similar)-[:CHOSE_APPROACH]->(decision:ArchitecturalDecision)
OPTIONAL MATCH (similar)-[:AFFECTS]->(component:Component)

RETURN
  similar.key as jira_key,
  similar.summary as summary,
  score as similarity_score,
  decision.approach as approach_used,
  decision.outcome as outcome,
  COLLECT(DISTINCT component.name) as components_changed
ORDER BY score DESC
```

**Expected Output**:
```
| jira_key  | summary                        | similarity_score | approach_used      | outcome  | components_changed      |
|-----------|--------------------------------|------------------|--------------------|----------|-------------------------|
| DRT-16890 | Fix card validation in checkout| 0.91             | Yup schema update  | Success  | [CardForm, CheckoutForm]|
| DRT-17102 | CVV validation fails on Amex   | 0.87             | Regex pattern fix  | Success  | [CardValidator]         |
```

---

### Phase 3: Integration with `/jira-to-github` Skills

#### Modified `/pull` Skill

```markdown
# Current: /pull <JIRA-KEY>

## Workflow Changes

**BEFORE Graph RAG**:
1. Fetch JIRA via Atlassian MCP
2. Detect repo from git remote
3. Write current-issue.md

**AFTER Graph RAG**:
1. Fetch JIRA via Atlassian MCP
2. Detect repo from git remote
3. **🆕 Extract concepts from JIRA summary/description**
   - Generate embedding for JIRA text
   - Query similar past issues
   - Identify affected concepts
4. **🆕 Predict affected repos**
   ```cypher
   MATCH (concept:Concept)<-[:IMPLEMENTS]-(c:Component)
   WHERE concept.name IN $jira_concepts
   RETURN DISTINCT c.repo, COUNT(c) as component_count
   ```
5. **🆕 Find related documentation**
   ```cypher
   MATCH (concept:Concept)-[:EXPLAINED_IN]->(doc:ConfluenceDoc)
   WHERE concept.name IN $jira_concepts
   RETURN doc.title, doc.url, concept.name
   ```
6. Write current-issue.md WITH:
   - Similar past issues
   - Predicted affected repos
   - Relevant Confluence docs (pre-filtered by graph)
   - Relevant Figma designs (if linked to concepts)

## Output Format

```markdown
# JIRA Analysis: DRT-17270

## Issue Details
[existing content]

## Graph RAG Insights

### Similar Past Issues
| JIRA | Summary | Similarity | Approach | Outcome |
|------|---------|------------|----------|---------|
| DRT-16890 | Fix card validation | 0.91 | Yup schema | Success |

### Predicted Impact
- **Primary Repo**: hosted-payment-page (7 components affected)
- **Secondary Repos**: esperanto (3 components import affected code)

### Relevant Documentation
- eProtect Integration Guide: https://confluence.../eprotect
- Card Validation Patterns: https://confluence.../validation

### Key Concepts
- Card Validation (12 implementations across repos)
- eProtect Tokenization (7 implementations)
```
```

#### Modified `/explore` Skill

**CRITICAL CHANGE**: Replace Agent 2 (Codebase Pattern Explorer) with Graph RAG queries

```markdown
# Current: /explore

## Agent 2: Codebase Pattern Explorer (Graph RAG Enhanced)

**Model**: haiku (fast, cheap for MCP queries)

**Task**: Use Graph RAG to find reference implementations

**Instructions**:

1. **Load JIRA concepts** from `current-issue.md` Graph RAG Insights section

2. **MCP Tool: `semantic_search`**
   ```json
   {
     "query": "<JIRA summary>",
     "repos": ["esperanto", "hosted-payment-page", "a-team-gaia"],
     "entity_types": ["Component", "Function"],
     "limit": 10
   }
   ```

3. **MCP Tool: `get_pattern_recommendation`**
   ```json
   {
     "use_case": "<extracted from JIRA>",
     "repo": "<primary repo from target-repo.md>"
   }
   ```

4. **MCP Tool: `cross_repo_search`**
   ```json
   {
     "concept": "<main concept from JIRA>",
     "include_docs": true
   }
   ```

5. **Read ONLY top 3 most relevant files** returned by semantic_search
   - Use Read tool with exact paths from graph results
   - NO grepping, NO globbing

6. **Consolidate findings into table**:
   ```markdown
   | Pattern | Repo | File | Usage Count | Test Coverage | Recommendation |
   |---------|------|------|-------------|---------------|----------------|
   | Redux Toolkit Form | esperanto | PaymentForm.tsx | 18 | 87% | ✅ Recommended |
   | React Hook Form | esperanto | AddCardForm.tsx | 5 | 92% | Alternative |
   ```

7. Write to `exploration-summary.md`

## Token Savings

**BEFORE**:
- Grep 100+ files across repo
- Read 20-30 potentially relevant files
- ~2M tokens in exploration

**AFTER**:
- Query graph: 3 MCP calls (~500 tokens)
- Read 3 targeted files (~60K tokens)
- ~65K tokens total

**Reduction**: 97% token savings
```

#### Modified `/plan` Skill

```markdown
# Current: /plan

## Graph RAG Enhancements

**Step 1: Load Context** (existing)
- exploration-summary.md
- current-issue.md

**Step 2: Query Architectural Decisions** (NEW)

Use MCP tool `query_architectural_decisions`:
```cypher
MATCH (jira:JiraIssue)-[:CHOSE_APPROACH]->(decision:ArchitecturalDecision)
WHERE jira.repo = $repo
  AND jira.type = $issue_type
  AND any(c IN jira.concepts WHERE c IN $current_concepts)

WITH decision, COUNT(jira) as usage_count
MATCH (jira)-[:CHOSE_APPROACH]->(decision)
MATCH (impl:Implementation)-[:FOLLOWS]->(decision)
MATCH (impl)<-[:COVERS]-(test:TestSuite)

RETURN
  decision.approach as approach,
  decision.context as context,
  usage_count,
  AVG(test.coverage) as avg_coverage,
  COUNT(CASE WHEN decision.outcome = 'Success' THEN 1 END) as successes,
  COUNT(CASE WHEN decision.outcome = 'Refactored' THEN 1 END) as refactors
ORDER BY successes DESC, avg_coverage DESC
```

**Step 3: Present Options with Graph-Informed Context**

```markdown
## Architectural Options

### Option A: Redux Toolkit Form Pattern (Recommended)
- **Usage**: 18 similar implementations in esperanto
- **Success Rate**: 16/18 (89%)
- **Avg Test Coverage**: 87%
- **Reference**: PaymentForm.tsx (95% coverage)
- **Trade-offs**: More boilerplate, better for complex forms

### Option B: React Hook Form
- **Usage**: 5 implementations in esperanto
- **Success Rate**: 5/5 (100%)
- **Avg Test Coverage**: 92%
- **Reference**: AddCardForm.tsx
- **Trade-offs**: Less boilerplate, lighter bundle size

### Option C: Formik
- **Usage**: 3 implementations
- **Success Rate**: 2/3 (67%) - 1 refactored to Redux
- **Avg Test Coverage**: 78%
- **Trade-offs**: Less maintained, older pattern
```

**Step 4: User Selection** (existing)

**Step 5: Generate Plan with Reference Implementations** (NEW)

```markdown
## Implementation Plan

### Chosen Approach: Redux Toolkit Form Pattern

### Reference Implementation
**Follow**: esperanto/packages/checkout/PaymentForm.tsx

### Key Files to Create/Modify

| File | Action | Reference Pattern | Line |
|------|--------|-------------------|------|
| CardForm.tsx | Create | PaymentForm.tsx:45-120 | - |
| cardFormSlice.ts | Create | paymentFormSlice.ts:15-67 | - |
| validateCard.ts | Update | Add CVV validation | 89 |

### Dependencies (from graph)
```
PaymentForm.tsx imports:
- useAppDispatch (from store)
- validateCardInput (from utils)
- CardValidator (from @kroger/hosted-payment-page)
```

Suggest same imports for new CardForm.
```
```

#### Modified `/code` and `/test` Skills

```markdown
# /code Implementation

## Graph RAG Enhancements

**Before implementation**:

1. **Load reference implementation** via MCP
   ```cypher
   MATCH (c:Component {name: $reference_component, repo: $repo})
   RETURN c.path, c.props, c.dependencies
   ```
   → Read exact file, no searching

2. **Validate imports** via MCP
   ```cypher
   MATCH (ref:Component {name: $reference_component})
   MATCH (ref)-[:IMPORTS]->(dep:Component)
   RETURN dep.name, dep.path, dep.repo
   ```
   → Suggest: "You'll also need to import: useAppDispatch, CardValidator"

3. **Check for similar functions** to avoid duplication
   ```cypher
   CALL db.index.vector.queryNodes('functionEmbeddings', 3, $new_function_embedding)
   YIELD node, score
   WHERE score > 0.9 AND node.repo = $repo
   RETURN node.name, node.path, score
   ```
   → Warn: "Similar function already exists: validateCVV in utils/validation.ts"

**After implementation**:

4. **Store implementation in graph**
   ```cypher
   CREATE (impl:Implementation {
     jiraKey: $jira_key,
     branch: $branch_name,
     timestamp: datetime()
   })
   MATCH (c:Component {path: $modified_file_path})
   MERGE (impl)-[:MODIFIED]->(c)
   ```

5. **Update architectural decision tracking**
   ```cypher
   MATCH (jira:JiraIssue {key: $jira_key})
   MATCH (decision:ArchitecturalDecision {approach: $chosen_approach})
   MERGE (jira)-[:CHOSE_APPROACH]->(decision)
   ```
```

---

## MCP Server Implementation

### GraphDB MCP Server

Create `mcp-servers/graph-rag/` with these tools:

```typescript
// mcp-servers/graph-rag/index.ts
import { Server } from '@modelcontextprotocol/sdk/server/index.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import { Neo4jService } from './neo4j-service.js';
import { OpenAIService } from './openai-service.js';

const neo4j = new Neo4jService(
  process.env.NEO4J_URI!,
  process.env.NEO4J_USER!,
  process.env.NEO4J_PASSWORD!
);

const openai = new OpenAIService(process.env.OPENAI_API_KEY!);

const server = new Server(
  {
    name: 'graph-rag-wallet',
    version: '1.0.0'
  },
  {
    capabilities: {
      tools: {}
    }
  }
);

// Tool 1: Semantic Search
server.setRequestHandler('tools/list', async () => ({
  tools: [
    {
      name: 'semantic_search',
      description: 'Search for code patterns across repos using semantic similarity',
      inputSchema: {
        type: 'object',
        properties: {
          query: {
            type: 'string',
            description: 'Natural language search query (e.g., "card validation logic")'
          },
          repos: {
            type: 'array',
            items: { type: 'string' },
            description: 'Filter by repos: ["esperanto", "hosted-payment-page", "a-team-gaia"]'
          },
          entity_types: {
            type: 'array',
            items: { type: 'string' },
            description: 'Filter by types: ["Component", "Function", "Hook", "API"]'
          },
          limit: {
            type: 'number',
            default: 5,
            description: 'Max results to return'
          },
          min_score: {
            type: 'number',
            default: 0.75,
            description: 'Minimum similarity score (0.0-1.0)'
          }
        },
        required: ['query']
      }
    },

    {
      name: 'find_similar_components',
      description: 'Find components similar to a reference component',
      inputSchema: {
        type: 'object',
        properties: {
          component_name: { type: 'string' },
          repo: { type: 'string' },
          threshold: { type: 'number', default: 0.8 }
        },
        required: ['component_name', 'repo']
      }
    },

    {
      name: 'impact_analysis',
      description: 'Analyze what repos/components are affected by changes',
      inputSchema: {
        type: 'object',
        properties: {
          component_name: { type: 'string' },
          repo: { type: 'string' },
          depth: { type: 'number', default: 3 }
        },
        required: ['component_name', 'repo']
      }
    },

    {
      name: 'get_pattern_recommendation',
      description: 'Get recommended patterns for a specific use case',
      inputSchema: {
        type: 'object',
        properties: {
          use_case: {
            type: 'string',
            description: 'e.g., "form state management", "API error handling"'
          },
          repo: { type: 'string' }
        },
        required: ['use_case', 'repo']
      }
    },

    {
      name: 'cross_repo_search',
      description: 'Search for concepts/patterns across all repos',
      inputSchema: {
        type: 'object',
        properties: {
          concept: { type: 'string' },
          include_docs: { type: 'boolean', default: true }
        },
        required: ['concept']
      }
    },

    {
      name: 'query_architectural_decisions',
      description: 'Get past architectural decisions for similar issues',
      inputSchema: {
        type: 'object',
        properties: {
          repo: { type: 'string' },
          issue_type: { type: 'string' },
          concepts: { type: 'array', items: { type: 'string' } }
        },
        required: ['repo']
      }
    },

    {
      name: 'find_similar_jira_issues',
      description: 'Find similar past JIRA issues',
      inputSchema: {
        type: 'object',
        properties: {
          jira_key: { type: 'string' },
          limit: { type: 'number', default: 5 }
        },
        required: ['jira_key']
      }
    },

    {
      name: 'store_implementation',
      description: 'Store implementation details in graph after code changes',
      inputSchema: {
        type: 'object',
        properties: {
          jira_key: { type: 'string' },
          branch: { type: 'string' },
          modified_files: { type: 'array', items: { type: 'string' } },
          chosen_approach: { type: 'string' },
          test_coverage: { type: 'number' }
        },
        required: ['jira_key', 'modified_files']
      }
    }
  ]
}));

server.setRequestHandler('tools/call', async (request) => {
  const { name, arguments: args } = request.params;

  switch (name) {
    case 'semantic_search': {
      // Generate embedding for query
      const queryEmbedding = await openai.generateEmbedding(args.query);

      // Build Cypher query with filters
      const cypherQuery = `
        CALL db.index.vector.queryNodes('componentEmbeddings', $limit, $embedding)
        YIELD node, score
        WHERE score >= $min_score
          ${args.repos ? 'AND node.repo IN $repos' : ''}
          ${args.entity_types ? 'AND labels(node)[0] IN $entity_types' : ''}
        RETURN
          node.name as name,
          labels(node)[0] as type,
          node.repo as repo,
          node.path as path,
          node.jsdoc as description,
          score
        ORDER BY score DESC
      `;

      const results = await neo4j.query(cypherQuery, {
        embedding: queryEmbedding,
        limit: args.limit || 5,
        min_score: args.min_score || 0.75,
        repos: args.repos,
        entity_types: args.entity_types
      });

      return {
        content: [{
          type: 'text',
          text: JSON.stringify(results, null, 2)
        }]
      };
    }

    case 'impact_analysis': {
      const cypherQuery = `
        MATCH (target:Component {name: $component_name, repo: $repo})
        CALL apoc.path.subgraphNodes(target, {
          relationshipFilter: "<IMPORTS|<USES|<CALLS",
          maxLevel: $depth
        })
        YIELD node
        WHERE node:Component OR node:API
        RETURN DISTINCT
          node.name as name,
          labels(node)[0] as type,
          node.repo as repo,
          node.path as path
      `;

      const results = await neo4j.query(cypherQuery, {
        component_name: args.component_name,
        repo: args.repo,
        depth: args.depth || 3
      });

      return {
        content: [{
          type: 'text',
          text: JSON.stringify({
            target: { name: args.component_name, repo: args.repo },
            affected: results,
            summary: {
              total_affected: results.length,
              by_repo: groupByRepo(results)
            }
          }, null, 2)
        }]
      };
    }

    case 'get_pattern_recommendation': {
      const cypherQuery = `
        MATCH (pattern:Pattern)<-[:IMPLEMENTS]-(c:Component)
        WHERE c.repo = $repo
          AND (
            toLower(pattern.name) CONTAINS toLower($use_case)
            OR toLower(pattern.type) CONTAINS toLower($use_case)
          )
        MATCH (c)<-[:COVERS]-(t:TestSuite)
        WITH pattern,
             COUNT(DISTINCT c) as usage_count,
             AVG(t.coverage) as avg_coverage,
             COLLECT(DISTINCT c.name)[0..3] as examples
        RETURN
          pattern.name as pattern,
          pattern.type as type,
          pattern.description as description,
          usage_count,
          round(avg_coverage * 100) / 100 as avg_test_coverage,
          examples
        ORDER BY usage_count DESC, avg_coverage DESC
        LIMIT 5
      `;

      const results = await neo4j.query(cypherQuery, {
        use_case: args.use_case,
        repo: args.repo
      });

      return {
        content: [{
          type: 'text',
          text: JSON.stringify(results, null, 2)
        }]
      };
    }

    // ... implement other tools similarly
  }
});

const transport = new StdioServerTransport();
await server.connect(transport);
```

### Add to `.mcp.json`

```json
{
  "mcpServers": {
    "atlassian": { ... },
    "figma": { ... },
    "graph-rag": {
      "command": "node",
      "args": ["./mcp-servers/graph-rag/dist/index.js"],
      "env": {
        "NEO4J_URI": "bolt://localhost:7687",
        "NEO4J_USER": "neo4j",
        "NEO4J_PASSWORD": "${NEO4J_PASSWORD}",
        "OPENAI_API_KEY": "${OPENAI_API_KEY}"
      }
    }
  }
}
```

---

## Infrastructure Setup

### Neo4j Docker Setup

```yaml
# infrastructure/docker-compose.yml
version: '3.8'

services:
  neo4j:
    image: neo4j:5.15.0-enterprise
    container_name: wallet-graph-rag
    ports:
      - "7474:7474"  # HTTP browser UI
      - "7687:7687"  # Bolt protocol
    volumes:
      - ./data/neo4j:/data           # Persistent data
      - ./data/neo4j-logs:/logs      # Logs
      - ./data/backups:/backups      # Manual backups
    environment:
      - NEO4J_AUTH=neo4j/${NEO4J_PASSWORD:-changeme}
      - NEO4J_PLUGINS=["apoc", "graph-data-science"]
      - NEO4J_apoc_export_file_enabled=true
      - NEO4J_apoc_import_file_enabled=true
      - NEO4J_dbms_memory_heap_max__size=4G
      - NEO4J_dbms_memory_pagecache_size=2G
      - NEO4J_server_memory_off__heap_max__size=2G
      - NEO4J_ACCEPT_LICENSE_AGREEMENT=yes
    restart: unless-stopped
    healthcheck:
      test: ["CMD-SHELL", "cypher-shell -u neo4j -p ${NEO4J_PASSWORD:-changeme} 'RETURN 1'"]
      interval: 10s
      timeout: 5s
      retries: 5

networks:
  default:
    name: wallet-dev-network
```

**Start Neo4j**:
```bash
cd infrastructure
NEO4J_PASSWORD="your-secure-password" docker-compose up -d
```

**Verify**:
- Browser UI: http://localhost:7474
- Bolt: bolt://localhost:7687

### Create Graph Schema

```cypher
// scripts/schema.cypher

// Create constraints for uniqueness
CREATE CONSTRAINT component_unique IF NOT EXISTS
FOR (c:Component) REQUIRE (c.repo, c.path) IS UNIQUE;

CREATE CONSTRAINT function_unique IF NOT EXISTS
FOR (f:Function) REQUIRE (f.repo, f.path, f.name) IS UNIQUE;

CREATE CONSTRAINT jira_unique IF NOT EXISTS
FOR (j:JiraIssue) REQUIRE j.key IS UNIQUE;

CREATE CONSTRAINT concept_unique IF NOT EXISTS
FOR (c:Concept) REQUIRE c.name IS UNIQUE;

// Create indexes for performance
CREATE INDEX component_name IF NOT EXISTS
FOR (c:Component) ON (c.name);

CREATE INDEX component_repo IF NOT EXISTS
FOR (c:Component) ON (c.repo);

CREATE INDEX function_name IF NOT EXISTS
FOR (f:Function) ON (f.name);

// Create vector indexes
CREATE VECTOR INDEX componentEmbeddings IF NOT EXISTS
FOR (c:Component) ON c.embedding
OPTIONS {
  indexConfig: {
    `vector.dimensions`: 1536,
    `vector.similarity_function`: 'cosine'
  }
};

CREATE VECTOR INDEX functionEmbeddings IF NOT EXISTS
FOR (f:Function) ON f.embedding
OPTIONS {
  indexConfig: {
    `vector.dimensions`: 1536,
    `vector.similarity_function`: 'cosine'
  }
};

CREATE VECTOR INDEX jiraEmbeddings IF NOT EXISTS
FOR (j:JiraIssue) ON j.embedding
OPTIONS {
  indexConfig: {
    `vector.dimensions`: 1536,
    `vector.similarity_function`: 'cosine'
  }
};
```

**Apply schema**:
```bash
docker exec -i wallet-graph-rag cypher-shell -u neo4j -p "$NEO4J_PASSWORD" < scripts/schema.cypher
```

---

## Implementation Roadmap

### Week 1-2: Infrastructure & Foundation
- [x] Set up Neo4j with Docker Compose
- [x] Create graph schema and indexes
- [ ] Build TypeScript ingestion pipeline
- [ ] Create basic MCP server skeleton
- [ ] Test connection from Claude Code

**Deliverable**: Working Neo4j instance with basic schema

### Week 2-3: Code Ingestion Pipeline
- [ ] Build TypeScript AST parser (ts-morph)
- [ ] Extract Components, Functions, Types, Hooks
- [ ] Extract import/dependency relationships
- [ ] Parse package.json for npm dependencies
- [ ] Create `/graph-ingest` skill

**Deliverable**: All 3 repos ingested into Neo4j

### Week 3-4: Semantic Layer
- [ ] Generate embeddings for all entities
- [ ] Create vector indexes
- [ ] Extract and link Concepts
- [ ] Identify Patterns from code analysis
- [ ] Test semantic search queries

**Deliverable**: Semantic search working across repos

### Week 4-5: MCP Server Development
- [ ] Implement `semantic_search` tool
- [ ] Implement `impact_analysis` tool
- [ ] Implement `get_pattern_recommendation` tool
- [ ] Implement `cross_repo_search` tool
- [ ] Add to `.mcp.json` and test from Claude

**Deliverable**: Working MCP server with 4 core tools

### Week 5-6: Skill Integration (Phase 1)
- [ ] Modify `/pull` to query similar issues
- [ ] Modify `/explore` Agent 2 to use Graph RAG
- [ ] Test full workflow on sample JIRA issue
- [ ] Measure token savings

**Deliverable**: `/pull` and `/explore` using Graph RAG

### Week 6-7: Skill Integration (Phase 2)
- [ ] Modify `/plan` to query architectural decisions
- [ ] Modify `/code` to validate imports
- [ ] Modify `/push` to store implementation in graph
- [ ] Test complete `/jira-to-github` workflow

**Deliverable**: Full workflow with Graph RAG

### Week 7-8: Advanced Features
- [ ] Implement incremental updates (watch git commits)
- [ ] Add `/graph-query` admin skill
- [ ] Add `/graph-similar` skill for JIRA analysis
- [ ] Build analytics queries (success metrics)
- [ ] Create backup automation

**Deliverable**: Production-ready Graph RAG system

---

## Performance & Cost Optimization

### Token Savings Analysis

**Current Workflow (without Graph RAG)**:
```
/pull:     ~50K tokens
/explore:  ~2M tokens (100 file reads + Grep results)
/plan:     ~500K tokens
/code:     ~1M tokens
/test:     ~800K tokens
Total:     ~4.35M tokens per JIRA issue
```

**With Graph RAG**:
```
/pull:     ~60K tokens (+10K for graph insights)
/explore:  ~100K tokens (3 targeted file reads, graph queries ~500 tokens each)
/plan:     ~200K tokens (graph-informed options)
/code:     ~500K tokens (reference implementations loaded precisely)
/test:     ~400K tokens
Total:     ~1.26M tokens per JIRA issue
```

**Savings**: 71% token reduction (~3M tokens saved per issue)

**Cost Impact** (at $3/M input tokens):
- Before: $13.05 per JIRA issue
- After: $3.78 per JIRA issue
- **Savings**: $9.27 per issue (71%)

### Query Performance

**Expected Latencies**:
- Semantic search (top 10): ~50ms
- Impact analysis (depth 3): ~100ms
- Pattern recommendation: ~80ms
- Similar JIRA issues: ~60ms

**Total MCP overhead per exploration**: ~300ms (acceptable)

### Storage Estimates

**Per Repository** (~5000 components, 10000 functions):
- Nodes: ~15K nodes × 1KB = 15 MB
- Relationships: ~30K relationships × 200B = 6 MB
- Embeddings: 15K × 1536 × 4B = 92 MB
- **Total per repo**: ~113 MB

**All 3 Repos**: ~340 MB (fits easily in free tier)

### Cost Breakdown

**One-Time Setup**:
- Embeddings: 45K entities × $0.02/1M tokens ≈ $15
- Neo4j setup: $0 (self-hosted Docker)

**Ongoing Monthly**:
- Query embeddings: ~100 explorations/month × $0.0002 = $0.02
- Neo4j hosting: $0 (Docker) or $65 (AuraDB Professional)
- Incremental re-indexing: ~500 files/month × $0.01 = $5

**Total monthly**: ~$5 (self-hosted) or $70 (AuraDB)

**ROI**: Token savings of $9.27/issue × 50 issues/month = $463.50/month
**Net savings**: $458/month (self-hosted) or $393/month (AuraDB)

---

## Success Metrics

Track these KPIs in the graph:

### Accuracy Metrics

```cypher
// Precision: % of suggested files that were actually modified
MATCH (jira:JiraIssue)-[:SUGGESTED_FILES]->(suggested:Component)
MATCH (jira)-[:MODIFIED_FILES]->(modified:Component)
WITH jira,
     COUNT(DISTINCT suggested) as suggested_count,
     SIZE([(s)<-[:MODIFIED_FILES]-(jira) WHERE s IN COLLECT(suggested) | s]) as correct_count
RETURN
  AVG(toFloat(correct_count) / suggested_count) as avg_precision,
  COUNT(jira) as total_issues

// Target: >80% precision
```

### Efficiency Metrics

```cypher
// Token savings
MATCH (jira:JiraIssue)
WHERE jira.tokensWithRag IS NOT NULL
RETURN
  AVG(jira.tokensWithoutRag) as avg_before,
  AVG(jira.tokensWithRag) as avg_after,
  AVG((jira.tokensWithoutRag - jira.tokensWithRag) / toFloat(jira.tokensWithoutRag)) * 100 as avg_savings_pct

// Target: >70% savings
```

### Quality Metrics

```cypher
// Test coverage of Graph RAG-suggested patterns
MATCH (jira:JiraIssue)-[:CHOSE_APPROACH]->(decision:ArchitecturalDecision)
WHERE jira.usedGraphRag = true
MATCH (impl:Implementation)-[:FOLLOWS]->(decision)
MATCH (impl)<-[:COVERS]-(test:TestSuite)
RETURN
  AVG(test.coverage) as avg_coverage,
  COUNT(impl) as implementations

// Target: >85% avg coverage
```

### Impact Analysis Accuracy

```cypher
// Did impact analysis correctly predict affected repos?
MATCH (jira:JiraIssue)-[:PREDICTED_AFFECTS]->(repo:Repository)
MATCH (jira)-[:ACTUALLY_MODIFIED]->(c:Component)-[:BELONGS_TO]->(actualRepo:Repository)
WITH jira,
     COLLECT(DISTINCT repo.name) as predicted,
     COLLECT(DISTINCT actualRepo.name) as actual
RETURN
  AVG(SIZE([r IN predicted WHERE r IN actual | r]) / toFloat(SIZE(predicted))) as precision,
  AVG(SIZE([r IN actual WHERE r IN predicted | r]) / toFloat(SIZE(actual))) as recall

// Target: >75% precision, >80% recall
```

---

## Backup & Maintenance

### Automated Backups

```bash
#!/bin/bash
# scripts/backup-graph.sh

BACKUP_DIR="./data/backups/$(date +%Y-%m-%d)"
mkdir -p "$BACKUP_DIR"

echo "🔄 Starting Neo4j backup..."

# Full database dump
docker exec wallet-graph-rag \
  neo4j-admin database dump neo4j \
  --to-path=/backups/$(date +%Y-%m-%d)

# Cypher export (for human readability)
docker exec wallet-graph-rag \
  cypher-shell -u neo4j -p "$NEO4J_PASSWORD" \
  "CALL apoc.export.cypher.all('/backups/export-$(date +%Y-%m-%d).cypher', {
    format: 'cypher-shell',
    useOptimizations: {type: 'UNWIND_BATCH', unwindBatchSize: 20}
  })"

echo "✅ Backup completed: $BACKUP_DIR"

# Cleanup old backups (keep last 30 days)
find ./data/backups -type d -mtime +30 -exec rm -rf {} \;
```

**Schedule daily backups**:
```bash
# Add to crontab
0 2 * * * /path/to/scripts/backup-graph.sh >> /var/log/neo4j-backup.log 2>&1
```

### Incremental Updates

```bash
#!/bin/bash
# scripts/watch-and-update.sh

# Watch for git commits in monitored repos
REPOS=(
  "/path/to/esperanto"
  "/path/to/hosted-payment-page"
  "/path/to/a-team-gaia"
)

for repo in "${REPOS[@]}"; do
  cd "$repo"

  # Get changed files since last update
  git diff --name-only HEAD~1 HEAD | while read file; do
    if [[ $file == *.ts || $file == *.tsx ]]; then
      echo "📝 Re-indexing: $file"
      node /path/to/scripts/ingest-file.js "$repo" "$file"
    fi
  done
done
```

---

## Security & Privacy

### Data Protection

**PII Handling**:
- Never store actual credit card numbers in graph
- Token values only (if needed for testing context)
- Anonymize user data in JIRA summaries

**Access Control**:
```cypher
// Neo4j role-based access (if using Enterprise)
CREATE ROLE developer;
GRANT READ {*} ON GRAPH neo4j TO developer;
GRANT WRITE {Component, Function, Implementation} ON GRAPH neo4j TO developer;
DENY WRITE {JiraIssue} ON GRAPH neo4j TO developer;  // Only automated ingestion
```

**Secrets Management**:
- Store Neo4j password in environment variables
- Never commit `.env` files
- Use `.claude/settings.local.json` for MCP credentials

---

## Future Enhancements

### Phase 2 Features (Post-Launch)

1. **Natural Language Query Interface**
   - `/graph ask "What components handle CVV validation?"`
   - Translate NL to Cypher via LLM

2. **Automated Pattern Mining**
   - Detect new patterns automatically
   - Suggest refactoring opportunities

3. **Dependency Visualization**
   - Generate Mermaid diagrams from graph
   - Show impact radius for changes

4. **Cross-Team Learning**
   - Share patterns with other teams (Loyalty, Checkout)
   - Build org-wide knowledge graph

5. **Predictive Analysis**
   - "This change is likely to break 3 tests"
   - "This pattern has 80% chance of needing refactor"

6. **Code Review Assistance**
   - Suggest reviewers based on expertise graph
   - Flag deviations from established patterns

---

## Appendix

### Example Cypher Queries

**Find all card validation utilities across repos**:
```cypher
MATCH (c:Component)-[:IMPLEMENTS]->(concept:Concept {name: 'Card Validation'})
RETURN c.name, c.repo, c.path
ORDER BY c.repo, c.name
```

**Impact analysis for CardForm change**:
```cypher
MATCH path = (hpp:Component {name: 'CardForm', repo: 'hosted-payment-page'})
             <-[:IMPORTS|USES*1..3]-(dependent)
WHERE dependent.repo IN ['esperanto', 'hosted-payment-page']
RETURN dependent.name, dependent.repo, length(path) as depth
ORDER BY depth, dependent.name
```

**Best practices for form state management**:
```cypher
MATCH (pattern:Pattern {type: 'state-management'})<-[:IMPLEMENTS]-(c:Component {repo: 'esperanto'})
WHERE c.type = 'Form'
MATCH (c)<-[:COVERS]-(t:TestSuite)
RETURN pattern.name, COUNT(c) as usage, AVG(t.coverage) as avg_coverage
ORDER BY usage DESC, avg_coverage DESC
```

### Technology Stack

| Component | Technology | Purpose |
|-----------|------------|---------|
| Graph DB | Neo4j 5.15 Enterprise | Storage & query engine |
| Vector Search | Neo4j Vector Index | Semantic similarity |
| Embeddings | OpenAI text-embedding-3-small | 1536-dim vectors |
| Code Parsing | ts-morph, @babel/parser | AST analysis |
| MCP Server | @modelcontextprotocol/sdk | Claude integration |
| Orchestration | Docker Compose | Local infrastructure |
| Backup | neo4j-admin + APOC | Data protection |

---

**END OF PLAN**
