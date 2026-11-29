// SCRUM-97 / ADM-5: Firestore rules for editing a service category.
//
// Run with the Auth and Firestore emulators, for example:
//   npx -y -p node@20 -p firebase-tools@latest firebase emulators:exec \
//     --only auth,firestore --project demo-servicepilot \
//     "node test/firestore/admin_category_edit_rules.mjs"
import assert from 'node:assert/strict';

const project = 'demo-servicepilot';
const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
const firestoreHost = process.env.FIRESTORE_EMULATOR_HOST;
assert.match(authHost ?? '', /^(127\.0\.0\.1|localhost):\d+$/);
assert.match(firestoreHost ?? '', /^(127\.0\.0\.1|localhost):\d+$/);

const root = `projects/${project}/databases/(default)/documents`;
const documents = `http://${firestoreHost}/v1/${root}`;

async function request(url, { method = 'GET', token, body, status = 200 } = {}) {
  const response = await fetch(url, {
    method,
    headers: {
      'Content-Type': 'application/json',
      ...(token && { Authorization: `Bearer ${token}` }),
    },
    ...(body && { body: JSON.stringify(body) }),
  });
  const data = await response.json();
  assert.equal(response.status, status, `${method} ${url}: ${JSON.stringify(data)}`);
  return data;
}

async function account(role, status = 'active') {
  const email = `${crypto.randomUUID()}@example.test`;
  const user = await request(
    `http://${authHost}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake-key`,
    {
      method: 'POST',
      body: { email, password: crypto.randomUUID(), returnSecureToken: true },
    },
  );
  await request(`${documents}/users/${user.localId}`, {
    method: 'PATCH',
    token: 'owner',
    body: {
      fields: Object.fromEntries(
        Object.entries({
          id: user.localId,
          role,
          status,
          email,
          fullName: 'Category Edit Rule User',
          phoneNumber: '012000000',
        }).map(([key, stringValue]) => [key, { stringValue }]),
      ),
    },
  });
  return user;
}

const categoryId = 'cat-plumbing';
const categoryUrl = `${documents}/categories/${categoryId}`;

// Seed an existing category and a provider linked to it by ID.
await request(categoryUrl, {
  method: 'PATCH',
  token: 'owner',
  body: {
    fields: {
      id: { stringValue: categoryId },
      name: { stringValue: 'Plumbing & Drainage' },
      description: { stringValue: 'Pipe leak repairs and drain unblocking.' },
      iconName: { stringValue: 'plumbing' },
      isActive: { booleanValue: true },
      providerCount: { integerValue: '9' },
      popularServices: {
        arrayValue: { values: [{ stringValue: 'Leak Detection' }] },
      },
      createdAt: { timestampValue: '2026-11-01T00:00:00Z' },
    },
  },
});
await request(`${documents}/providers/prov-dara`, {
  method: 'PATCH',
  token: 'owner',
  body: {
    fields: {
      id: { stringValue: 'prov-dara' },
      name: { stringValue: 'Dara Plumbing Co.' },
      categoryIds: {
        arrayValue: { values: [{ stringValue: categoryId }, { stringValue: 'cat-ac' }] },
      },
    },
  },
});

const seeded = await request(categoryUrl);

/** PATCH only the listed fields, as the app's partial update does. */
function editCategory(fields, token, status) {
  const mask = Object.keys(fields)
    .map((field) => `updateMask.fieldPaths=${encodeURIComponent(field)}`)
    .join('&');
  return request(`${categoryUrl}?${mask}&currentDocument.exists=true`, {
    method: 'PATCH',
    token,
    status,
    body: { fields },
  });
}

const validEdit = {
  name: { stringValue: 'Plumbing, Pumps & Drains' },
  description: {
    stringValue: 'Leak repairs, water pump installs, bathroom fixtures and blocked drains.',
  },
  updatedAt: { timestampValue: new Date().toISOString() },
};

const [admin, suspendedAdmin, homeowner, provider, company, technician] =
  await Promise.all([
    account('admin', 'active'),
    account('admin', 'suspended'),
    account('homeowner', 'active'),
    account('independent_provider', 'active'),
    account('company', 'active'),
    account('company_technician', 'active'),
  ]);

// 1. Signed-out, non-admin and suspended admin edits are refused.
for (const token of [
  undefined,
  homeowner.idToken,
  provider.idToken,
  company.idToken,
  technician.idToken,
  suspendedAdmin.idToken,
]) {
  await editCategory(validEdit, token, 403);
}

// 2. Invalid edits by an active admin are refused.
const invalidEdits = [
  { name: { stringValue: '' } },
  { name: { stringValue: '   ' } },
  { name: { stringValue: 'A'.repeat(101) } },
  { description: { stringValue: ' \n ' } },
  { description: { stringValue: 'B'.repeat(501) } },
  { id: { stringValue: 'cat-plumbing-2' } },
  { createdAt: { timestampValue: '2026-11-20T00:00:00Z' } },
  { unexpected: { stringValue: 'x' } },
];
for (const fields of invalidEdits) {
  await editCategory(fields, admin.idToken, 403);
}

// 3. Every refused edit left the record exactly as seeded.
const afterRefusals = await request(categoryUrl);
assert.deepEqual(afterRefusals.fields, seeded.fields);
assert.equal(afterRefusals.updateTime, seeded.updateTime);

// 4. A valid admin edit succeeds and keeps the ID and other fields.
const edited = await editCategory(validEdit, admin.idToken, 200);
assert.equal(edited.fields.id.stringValue, categoryId);
assert.equal(edited.fields.name.stringValue, 'Plumbing, Pumps & Drains');
for (const kept of ['iconName', 'isActive', 'providerCount', 'popularServices', 'createdAt']) {
  assert.deepEqual(edited.fields[kept], seeded.fields[kept], kept);
}

// 5. Homeowner discovery reads the new text; the provider link is untouched.
const listAsHomeowner = await request(`${documents}:runQuery`, {
  method: 'POST',
  token: homeowner.idToken,
  body: {
    structuredQuery: {
      from: [{ collectionId: 'categories' }],
      where: {
        fieldFilter: {
          field: { fieldPath: 'isActive' },
          op: 'EQUAL',
          value: { booleanValue: true },
        },
      },
    },
  },
});
const discovered = listAsHomeowner.find(
  (row) => row.document?.fields?.id?.stringValue === categoryId,
);
assert.equal(discovered?.document.fields.name.stringValue, 'Plumbing, Pumps & Drains');

const linkedProvider = await request(`${documents}/providers/prov-dara`, { token: 'owner' });
assert.deepEqual(
  linkedProvider.fields.categoryIds.arrayValue.values.map((v) => v.stringValue),
  [categoryId, 'cat-ac'],
);

console.log(
  'ADM-5 category edit: admin-only, invalid edits refused with record unchanged, ID and links kept, discovery updated.',
);
