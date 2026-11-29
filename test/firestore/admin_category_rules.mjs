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

async function account(role, status = 'active', email = `${crypto.randomUUID()}@example.test`) {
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
          fullName: 'Category Rule User',
          phoneNumber: '012000000',
        }).map(([key, stringValue]) => [key, { stringValue }]),
      ),
    },
  });
  return user;
}

function categoryFields({
  id = 'cat-pest-control',
  name = 'Pest Control',
  description = 'Termite treatment, rodent control, and home spraying.',
  iconName = 'cleaning',
  isActive = true,
  providerCount = 0,
} = {}) {
  return {
    id: { stringValue: id },
    name: { stringValue: name },
    description: { stringValue: description },
    iconName: { stringValue: iconName },
    isActive: { booleanValue: isActive },
    providerCount: { integerValue: String(providerCount) },
  };
}

function createCategory(docId, fields, token, status = 200) {
  return request(
    `${documents}/categories?documentId=${encodeURIComponent(docId)}`,
    {
      method: 'POST',
      token,
      status,
      body: { fields },
    },
  );
}

const [admin, suspendedAdmin, homeowner, provider, company, technician, unverifiedBootstrap] =
  await Promise.all([
    account('admin', 'active'),
    account('admin', 'suspended'),
    account('homeowner', 'active'),
    account('independent_provider', 'active'),
    account('company', 'active'),
    account('company_technician', 'active'),
    account('homeowner', 'active', `admin-${crypto.randomUUID()}@servicepilot.app`),
  ]);

// 1. Unauthorized & inactive admin accounts cannot create categories
for (const token of [
  undefined,
  homeowner.idToken,
  provider.idToken,
  company.idToken,
  technician.idToken,
  suspendedAdmin.idToken,
  unverifiedBootstrap.idToken,
]) {
  await createCategory('cat-unauth', categoryFields({ id: 'cat-unauth' }), token, 403);
}

// 2. Active admin with invalid data creates no category
const invalidCases = [
  ['cat-empty-name', categoryFields({ id: 'cat-empty-name', name: '' })],
  ['cat-blank-name', categoryFields({ id: 'cat-blank-name', name: '   \t ' })],
  ['cat-long-name', categoryFields({ id: 'cat-long-name', name: 'A'.repeat(101) })],
  ['cat-blank-desc', categoryFields({ id: 'cat-blank-desc', description: '   ' })],
  ['cat-long-desc', categoryFields({ id: 'cat-long-desc', description: 'B'.repeat(501) })],
  ['cat-mismatch', categoryFields({ id: 'cat-other-id' })],
  [
    'cat-extra-field',
    { ...categoryFields({ id: 'cat-extra-field' }), unexpected: { stringValue: 'x' } },
  ],
];
for (const [docId, fields] of invalidCases) {
  await createCategory(docId, fields, admin.idToken, 403);
}

// Missing required description field
const { description: _omitted, ...missingDescription } = categoryFields({
  id: 'cat-missing-desc',
});
await createCategory('cat-missing-desc', missingDescription, admin.idToken, 403);

// 3. Valid creation by active admin succeeds and appears in customer discovery
const created = await createCategory(
  'cat-pest-control',
  categoryFields(),
  admin.idToken,
  200,
);
assert.equal(created.fields.name.stringValue, 'Pest Control');
assert.equal(created.fields.isActive.booleanValue, true);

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
assert.ok(
  listAsHomeowner.some(
    (row) => row.document?.fields?.name?.stringValue === 'Pest Control',
  ),
  'Newly created active category must be visible in homeowner category discovery',
);

const publicRead = await request(`${documents}/categories/cat-pest-control`);
assert.equal(
  publicRead.fields.description.stringValue,
  'Termite treatment, rodent control, and home spraying.',
);

console.log(
  'ADM-4 category creation, invalid payload rejection, admin-only enforcement, and discovery visibility passed.',
);
