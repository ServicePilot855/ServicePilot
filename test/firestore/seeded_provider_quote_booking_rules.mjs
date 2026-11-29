import assert from 'node:assert/strict';

const project = 'demo-servicepilot';
const { FIREBASE_AUTH_EMULATOR_HOST: auth, FIRESTORE_EMULATOR_HOST: firestore } = process.env;
assert.match(auth ?? '', /^(127\.0\.0\.1|localhost):\d+$/);
assert.match(firestore ?? '', /^(127\.0\.0\.1|localhost):\d+$/);

const prefix = `projects/${project}/databases/(default)/documents`;
const documents = `http://${firestore}/v1/${prefix}`;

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

function toValue(value) {
  if (value === null) return { nullValue: null };
  if (typeof value === 'boolean') return { booleanValue: value };
  if (typeof value === 'number') return { doubleValue: value };
  if (Array.isArray(value)) return { arrayValue: { values: value.map(toValue) } };
  if (typeof value === 'object' && value.timestampValue) return value;
  return { stringValue: String(value) };
}

function fields(data) {
  return Object.fromEntries(Object.entries(data).map(([k, v]) => [k, toValue(v)]));
}

const write = (path, data, token, status = 200) =>
  request(`${documents}/${path}`, {
    method: 'PATCH',
    token,
    body: { fields: fields(data) },
    status,
  });

const commit = (token, writes, status = 200) =>
  request(`${documents}:commit`, {
    method: 'POST',
    token,
    body: { writes },
    status,
  });

const patch = (path, data, now = []) => ({
  update: { name: `${prefix}/${path}`, fields: fields(data) },
  updateMask: { fieldPaths: Object.keys(data) },
  updateTransforms: now.map((fieldPath) => ({ fieldPath, setToServerValue: 'REQUEST_TIME' })),
  currentDocument: { exists: true },
});

async function account(role, { status = 'active', companyId, emailVerified = true, email } = {}) {
  const userEmail = email ?? `${crypto.randomUUID()}@example.test`;
  const password = crypto.randomUUID();
  const authApi = `http://${auth}/identitytoolkit.googleapis.com/v1`;
  await request(`${authApi}/projects/${project}/accounts`, {
    method: 'POST',
    token: 'owner',
    body: { email: userEmail, password, emailVerified },
  });
  const { localId: id, idToken: token } = await request(
    `${authApi}/accounts:signInWithPassword?key=fake-key`,
    {
      method: 'POST',
      body: { email: userEmail, password, returnSecureToken: true },
    },
  );
  await write(
    `users/${id}`,
    {
      id,
      fullName: `${role}-${id.slice(0, 6)}`,
      email: userEmail,
      phoneNumber: '+85512345678',
      role,
      status,
      ...(role === 'company' && { companyId: companyId ?? id }),
    },
    'owner',
  );
  return { id, token, email: userEmail };
}

const [customer, seededIndepUser, seededCompUser, standardUser, outsider, unverifiedIndep] =
  await Promise.all([
    account('homeowner'),
    account('independent_provider', { emailVerified: true, email: 'technician@test.com' }),
    account('company', { emailVerified: true, email: 'company@test.com' }),
    account('independent_provider', { emailVerified: false }),
    account('independent_provider', { emailVerified: true }),
    account('independent_provider', { emailVerified: false, email: 'unverified-seed@test.com' }),
  ]);

const seededIndepId = 'prov-virak-ac';
const seededCompId = 'prov-fixco-company';
const unverifiedSeedId = 'prov-unverified-seed';

await Promise.all([
  write(
    `providers/${seededIndepId}`,
    {
      id: seededIndepId,
      name: 'Virak Chan',
      email: seededIndepUser.email,
      type: 'independent',
      status: 'active',
    },
    'owner',
  ),
  write(
    `providers/${seededCompId}`,
    {
      id: seededCompId,
      name: 'Phnom Penh Fix Co.',
      email: seededCompUser.email,
      type: 'company',
      status: 'active',
    },
    'owner',
  ),
  write(
    `providers/${standardUser.id}`,
    {
      id: standardUser.id,
      name: 'Standard Tech',
      email: standardUser.email,
      providerType: 'independent',
      status: 'active',
      isVerified: true,
    },
    'owner',
  ),
  write(
    `providers/${unverifiedSeedId}`,
    {
      id: unverifiedSeedId,
      name: 'Unverified Email Seed',
      email: unverifiedIndep.email,
      type: 'independent',
      status: 'active',
    },
    'owner',
  ),
]);

const appointmentDate = { timestampValue: '2026-12-06T03:00:00Z' };

async function verifyQuoteToConfirm({
  providerAccount,
  providerId,
  providerType,
}) {
  const offeringId = `off-${providerId}`;
  await write(
    `offerings/${offeringId}`,
    {
      id: offeringId,
      providerId,
      categoryId: 'cat-ac',
      title: 'Inverter PCB Diagnosis',
      description: 'Diagnostic and quote inspection.',
      pricingMode: 'quote_required',
      isActive: true,
    },
    'owner',
  );

  const quoteId = crypto.randomUUID();
  await write(
    `quoteRequests/${quoteId}`,
    {
      id: quoteId,
      customerId: customer.id,
      customerName: 'Homeowner',
      providerId,
      providerName: `Provider ${providerType}`,
      offeringId,
      offeringTitle: 'Inverter PCB Diagnosis',
      categoryId: 'cat-ac',
      categoryName: 'Air Conditioner Repair & Care',
      description: 'Inverter unit clicks loudly and shows E5 fault.',
      photos: [],
      status: 'requested',
      createdAt: { timestampValue: '2026-11-29T02:00:00Z' },
    },
    customer.token,
  );

  // Provider prices quote -> customer approves -> customer creates Pending booking
  await commit(providerAccount.token, [
    patch(`quoteRequests/${quoteId}`, { status: 'quoted', quotedPrice: 85.0 }, [
      'quotedAt',
      'updatedAt',
    ]),
  ]);
  await commit(customer.token, [
    patch(`quoteRequests/${quoteId}`, { status: 'approved', approvedPrice: 85.0 }, [
      'approvedAt',
      'updatedAt',
    ]),
  ]);

  const bookingId = crypto.randomUUID();
  const preview = `providers/${providerId}/incomingBookingRequests/${bookingId}`;
  const bookingPath = `bookings/${bookingId}`;
  const previewFields = {
    ...fields({
      serviceTitle: 'Inverter PCB Diagnosis',
      description: 'Inverter unit clicks loudly and shows E5 fault.',
    }),
    appointmentDate,
  };
  const bookingFields = {
    ...fields({
      id: bookingId,
      customerId: customer.id,
      providerId,
      status: 'pending',
      serviceType: 'Inverter PCB Diagnosis',
      description: 'Inverter unit clicks loudly and shows E5 fault.',
      address: 'House 12, Street 271, Toul Kork',
      totalPrice: 85.0,
      quoteId,
    }),
    appointmentDate,
  };

  await commit(customer.token, [
    { update: { name: `${prefix}/${bookingPath}`, fields: bookingFields } },
    { update: { name: `${prefix}/${preview}`, fields: previewFields } },
    patch(`quoteRequests/${quoteId}`, { bookingId }, ['updatedAt']),
  ]);

  // Addressed provider lists & opens the Pending preview
  const inbox = await request(`${documents}/providers/${providerId}/incomingBookingRequests`, {
    token: providerAccount.token,
  });
  assert.ok(inbox.documents?.some((doc) => doc.name.endsWith(`/${bookingId}`)));
  await request(`${documents}/${preview}`, { token: providerAccount.token });

  // Unrelated provider cannot read preview, confirm booking, or read private booking
  await request(`${documents}/${preview}`, { token: outsider.token, status: 403 });
  await request(`${documents}/${bookingPath}`, { token: outsider.token, status: 403 });
  await commit(
    outsider.token,
    [
      {
        update: {
          name: `${prefix}/${bookingPath}`,
          fields: {
            ...fields({ status: 'confirmed', confirmedBy: outsider.id }),
            confirmedAppointmentAt: appointmentDate,
          },
        },
        updateMask: {
          fieldPaths: ['status', 'confirmedBy', 'confirmedAppointmentAt'],
        },
        updateTransforms: [
          { fieldPath: 'confirmedAt', setToServerValue: 'REQUEST_TIME' },
        ],
      },
      { delete: `${prefix}/${preview}` },
    ],
    403,
  );

  // Addressed provider confirms the Pending booking (using auth UID for confirmedBy)
  await commit(providerAccount.token, [
    {
      update: {
        name: `${prefix}/${bookingPath}`,
        fields: {
          ...fields({ status: 'confirmed', confirmedBy: providerAccount.id }),
          confirmedAppointmentAt: appointmentDate,
        },
      },
      updateMask: {
        fieldPaths: ['status', 'confirmedBy', 'confirmedAppointmentAt', 'technicianId', 'technicianName'],
      },
      updateTransforms: [
        { fieldPath: 'confirmedAt', setToServerValue: 'REQUEST_TIME' },
        { fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME' },
      ],
    },
    { delete: `${prefix}/${preview}` },
  ]);

  // Confirmed booking keeps quoteId, providerId, approved amount and is readable by provider
  const confirmed = (
    await request(`${documents}/${bookingPath}`, { token: providerAccount.token })
  ).fields;
  assert.equal(confirmed.status.stringValue, 'confirmed');
  assert.equal(confirmed.providerId.stringValue, providerId);
  assert.equal(confirmed.quoteId.stringValue, quoteId);
  assert.equal(Number(confirmed.totalPrice.doubleValue ?? confirmed.totalPrice.integerValue), 85);
  assert.equal(confirmed.confirmedBy.stringValue, providerAccount.id);

  // Unrelated provider still cannot read the confirmed booking
  await request(`${documents}/${bookingPath}`, { token: outsider.token, status: 403 });
}

await verifyQuoteToConfirm({
  providerAccount: seededIndepUser,
  providerId: seededIndepId,
  providerType: 'independent',
});
await verifyQuoteToConfirm({
  providerAccount: seededCompUser,
  providerId: seededCompId,
  providerType: 'company',
});
await verifyQuoteToConfirm({
  providerAccount: standardUser,
  providerId: standardUser.id,
  providerType: 'independent',
});

// Unverified email matching a seeded provider profile cannot read/confirm its inbox
const unverifiedBookingId = crypto.randomUUID();
await commit('owner', [
  {
    update: {
      name: `${prefix}/providers/${unverifiedSeedId}/incomingBookingRequests/${unverifiedBookingId}`,
      fields: {
        ...fields({ serviceTitle: 'Blocked Check', description: 'Unverified seed test' }),
        appointmentDate,
      },
    },
  },
]);
await request(`${documents}/providers/${unverifiedSeedId}/incomingBookingRequests`, {
  token: unverifiedIndep.token,
  status: 403,
});

console.log(
  'SCRUM-200 seeded independent/company quote-to-booking confirmation, standard path, and isolation passed.',
);
