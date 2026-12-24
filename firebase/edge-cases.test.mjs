import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { after, before, test } from 'node:test';
import { assertFails, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { initializeApp, deleteApp } from 'firebase/app';
import { GoogleAuthProvider, applyActionCode, connectAuthEmulator, createUserWithEmailAndPassword,
  getAuth, sendEmailVerification, signInWithCredential } from 'firebase/auth';
import { connectFirestoreEmulator, doc, getDoc, getDocs, getFirestore, serverTimestamp, setDoc, updateDoc,
  writeBatch, collection, query, where } from 'firebase/firestore';
import { restoreWorkspace } from './restore-workspace.mjs';

const PROJECT = 'demo-ftcteamhub';
const id = () => randomUUID().toUpperCase();
const google = (email) => ({ email, name: email.split('@')[0], email_verified: true,
  firebase: { sign_in_provider: 'google.com' } });
const emailOf = (name) => name + '@example.test';
const memberPath = (team, uid) => `workspaces/${team}/members/${uid}`;
const invitePath = (team, email) => `workspaces/${team}/invites/${email}`;
const indexDoc = (db, uid, team) => doc(db, 'workspaceUsers', uid, 'memberships', team);
const recordPath = (team, kind, key) => `workspaces/${team}/records/${kind}:${key}`;
const financePath = (team, kind, key) => `workspaces/${team}/financeRecords/${kind}:${key}`;

let environment;
let sequence = 0;
const nextTeam = (label = 'team') => `edge-${label}-${++sequence}`;

function record({ key, actor, kind, fields, revision = id(), prior = '', author = actor, deleted = false }) {
  return { kind, key, author, actor, revision, prior, deleted, updatedAt: serverTimestamp(), data: fields };
}

function context(uid, claims = google(emailOf(uid))) {
  return environment.authenticatedContext(uid, claims).firestore();
}

async function createWorkspace(adminId, { team = nextTeam(), name = 'Edge Team', number = 12345 } = {}) {
  const db = context(adminId);
  const batch = writeBatch(db);
  batch.set(doc(db, 'workspaces', team), {
    name, number, createdBy: adminId, createdAt: serverTimestamp()
  });
  batch.set(doc(db, memberPath(team, adminId)), {
    name: adminId, role: 'admin', active: true, joinedAt: serverTimestamp()
  });
  batch.set(indexDoc(db, adminId, team), { joinedAt: serverTimestamp() });
  await batch.commit();
  return { team, adminId, db };
}

async function seedMember(team, memberId, role) {
  await environment.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, memberPath(team, memberId)), {
      name: memberId, role, active: true, joinedAt: serverTimestamp()
    });
    await setDoc(doc(db, 'workspaceUsers', memberId, 'memberships', team), { joinedAt: serverTimestamp() });
  });
  return context(memberId);
}

async function addMember(team, adminId, memberId, role) {
  const adminDb = context(adminId);
  const email = emailOf(memberId);
  await setDoc(doc(adminDb, invitePath(team, email)), {
    role, active: true, invitedBy: adminId, invitedAt: serverTimestamp()
  });
  const memberDb = context(memberId);
  const batch = writeBatch(memberDb);
  batch.set(doc(memberDb, memberPath(team, memberId)), {
    name: memberId, role, active: true, joinedAt: serverTimestamp()
  });
  batch.set(indexDoc(memberDb, memberId, team), { joinedAt: serverTimestamp() });
  batch.update(doc(memberDb, invitePath(team, email)), {
    active: false, acceptedBy: memberId
  });
  await batch.commit();
  return memberDb;
}

function budgetFields(key, overrides = {}) {
  return { id: key, name: 'Mechanical parts', plannedCents: 50000, season: 2026,
    created: Date.now(), updated: Date.now(), ...overrides };
}
function entryFields(key, requestedBy, overrides = {}) {
  return { id: key, kind: 'expense', amountCents: 10000, paidCents: 0, date: Date.now(),
    vendor: 'AndyMark', purpose: 'Replacement motor', status: 'submitted', requestedBy,
    season: 2026, created: Date.now(), updated: Date.now(), ...overrides };
}
function purchaseFields(key, requestedBy, overrides = {}) {
  return { id: key, title: 'M3 locknuts', vendor: 'REV Robotics', estimatedCents: 4200,
    status: 'submitted', requestedBy, season: 2026, notes: '', created: Date.now(),
    updated: Date.now(), ...overrides };
}
function partFields(key, overrides = {}) {
  return { id: key, robotRevision: 'Comp v2', partName: 'goBILDA 5203 motor', partNumber: '5203-2402',
    requiredCount: 4, onHandCount: 1, unitCents: 3499, supplier: 'goBILDA', notes: '',
    created: Date.now(), updated: Date.now(), ...overrides };
}
function meetingFields(key, overrides = {}) {
  return { id: key, title: 'Strategy review', date: Date.now(), facilitator: 'Mentor',
    agenda: 'Pick list order', notes: '', decisions: '', attendance: [], created: Date.now(),
    updated: Date.now(), ...overrides };
}

async function seedFinance(team, adminId, kind, key, fields) {
  const db = context(adminId);
  const docPath = financePath(team, kind, key);
  const value = record({ kind, key, actor: adminId, fields });
  await setDoc(doc(db, docPath), value);
  return { db, path: docPath, value, fields };
}

before(async () => {
  environment = await initializeTestEnvironment({ projectId: PROJECT });
  await environment.clearFirestore();
});

after(async () => { if (environment) await environment.cleanup(); });

// ---------------------------------------------------------------------------
// Team creation and admin-code membership
// ---------------------------------------------------------------------------

test('team creation creates the workspace, first admin membership and index atomically', async () => {
  const admin = 'founder-admin';
  const { team, db } = await createWorkspace(admin, { name: 'New FTC Team', number: 4242 });
  const workspace = await getDoc(doc(db, 'workspaces', team));
  assert.equal(workspace.data().name, 'New FTC Team');
  assert.equal(workspace.data().number, 4242);
  assert.equal(workspace.data().createdBy, admin);
  assert.equal((await getDoc(doc(db, memberPath(team, admin)))).data().role, 'admin');
  assert.equal((await getDoc(indexDoc(db, admin, team))).exists(), true);
  const roster = await getDocs(query(collection(db, 'workspaces', team, 'members'), where('active', '==', true)));
  assert.equal(roster.size, 1);
});

test('team creation refuses to claim an existing workspace code', async () => {
  const admin = 'first-founder';
  const { team } = await createWorkspace(admin);
  const second = 'second-founder';
  const db = context(second);
  const batch = writeBatch(db);
  batch.set(doc(db, 'workspaces', team), { name: 'Claimed', number: 9999,
    createdBy: second, createdAt: serverTimestamp() });
  batch.set(doc(db, memberPath(team, second)), { name: second, role: 'admin', active: true,
    joinedAt: serverTimestamp() });
  batch.set(indexDoc(db, second, team), { joinedAt: serverTimestamp() });
  await assertFails(batch.commit());
  let creator;
  await environment.withSecurityRulesDisabled(async (ctx) => {
    creator = (await getDoc(doc(ctx.firestore(), 'workspaces', team))).data().createdBy;
  });
  assert.equal(creator, admin);
});

test('team creation rejects an unverified email account', async () => {
  const admin = 'unverified-founder';
  const db = context(admin, { ...google(emailOf(admin)), email_verified: false });
  const team = nextTeam('unverified');
  const batch = writeBatch(db);
  batch.set(doc(db, 'workspaces', team), { name: 'No', number: 1, createdBy: admin, createdAt: serverTimestamp() });
  batch.set(doc(db, memberPath(team, admin)), { name: admin, role: 'admin', active: true,
    joinedAt: serverTimestamp() });
  batch.set(indexDoc(db, admin, team), { joinedAt: serverTimestamp() });
  await assertFails(batch.commit());
});

test('team creation rejects an unsupported sign-in provider', async () => {
  const admin = 'anonymous-founder';
  const db = context(admin, { email: emailOf(admin), email_verified: true,
    firebase: { sign_in_provider: 'anonymous' } });
  const team = nextTeam('provider');
  const batch = writeBatch(db);
  batch.set(doc(db, 'workspaces', team), { name: 'No', number: 1, createdBy: admin, createdAt: serverTimestamp() });
  batch.set(doc(db, memberPath(team, admin)), { name: admin, role: 'admin', active: true,
    joinedAt: serverTimestamp() });
  batch.set(indexDoc(db, admin, team), { joinedAt: serverTimestamp() });
  await assertFails(batch.commit());
});

test('team creation rejects a batch that omits the membership index', async () => {
  const admin = 'no-index-founder';
  const db = context(admin);
  const team = nextTeam('no-index');
  const batch = writeBatch(db);
  batch.set(doc(db, 'workspaces', team), { name: 'No index', number: 1, createdBy: admin,
    createdAt: serverTimestamp() });
  batch.set(doc(db, memberPath(team, admin)), { name: admin, role: 'admin', active: true,
    joinedAt: serverTimestamp() });
  await assertFails(batch.commit());
  let exists;
  await environment.withSecurityRulesDisabled(async (ctx) => {
    exists = (await getDoc(doc(ctx.firestore(), 'workspaces', team))).exists();
  });
  assert.equal(exists, false);
});

test('team creation rejects a standalone workspace document without its admin membership and index', async () => {
  const admin = 'standalone-founder';
  const db = context(admin);
  const team = nextTeam('standalone');
  await assertFails(setDoc(doc(db, 'workspaces', team), { name: 'Standalone', number: 1,
    createdBy: admin, createdAt: serverTimestamp() }));
});

test('team creation rejects a workspace created for another account', async () => {
  const admin = 'wrong-creator';
  const db = context(admin);
  const team = nextTeam('creator');
  const batch = writeBatch(db);
  batch.set(doc(db, 'workspaces', team), { name: 'Forged', number: 1, createdBy: 'someone-else',
    createdAt: serverTimestamp() });
  batch.set(doc(db, memberPath(team, admin)), { name: admin, role: 'admin', active: true,
    joinedAt: serverTimestamp() });
  batch.set(indexDoc(db, admin, team), { joinedAt: serverTimestamp() });
  await assertFails(batch.commit());
});

for (const badCode of ['abc', 'UPPER-CASE', 'has space', 'bad_code']) {
  test(`team creation rejects invalid workspace code "${badCode}"`, async () => {
    const admin = 'bad-code-founder';
    const db = context(admin);
    const batch = writeBatch(db);
    batch.set(doc(db, 'workspaces', badCode), { name: 'Bad code', number: 1, createdBy: admin,
      createdAt: serverTimestamp() });
    batch.set(doc(db, memberPath(badCode, admin)), { name: admin, role: 'admin', active: true,
      joinedAt: serverTimestamp() });
    batch.set(indexDoc(db, admin, badCode), { joinedAt: serverTimestamp() });
    await assertFails(batch.commit());
  });
}

for (const [label, number] of [['zero', 0], ['too large', 1000000], ['string', '12345']]) {
  test(`team creation rejects team number ${label}`, async () => {
    const admin = 'bad-number-founder';
    const db = context(admin);
    const team = nextTeam('number');
    const batch = writeBatch(db);
    batch.set(doc(db, 'workspaces', team), { name: 'Bad number', number, createdBy: admin,
      createdAt: serverTimestamp() });
    batch.set(doc(db, memberPath(team, admin)), { name: admin, role: 'admin', active: true,
      joinedAt: serverTimestamp() });
    batch.set(indexDoc(db, admin, team), { joinedAt: serverTimestamp() });
    await assertFails(batch.commit());
  });
}

for (const [label, name] of [['empty', ''], ['overlong', 'x'.repeat(81)]]) {
  test(`team creation rejects ${label} team name`, async () => {
    const admin = 'bad-name-founder';
    const db = context(admin);
    const team = nextTeam('name');
    const batch = writeBatch(db);
    batch.set(doc(db, 'workspaces', team), { name, number: 1, createdBy: admin,
      createdAt: serverTimestamp() });
    batch.set(doc(db, memberPath(team, admin)), { name: admin, role: 'admin', active: true,
      joinedAt: serverTimestamp() });
    batch.set(indexDoc(db, admin, team), { joinedAt: serverTimestamp() });
    await assertFails(batch.commit());
  });
}

test('team creation rejects unknown workspace fields', async () => {
  const admin = 'extra-field-founder';
  const db = context(admin);
  const team = nextTeam('extra');
  const batch = writeBatch(db);
  batch.set(doc(db, 'workspaces', team), { name: 'Extra', number: 1, createdBy: admin,
    createdAt: serverTimestamp(), hidden: true });
  batch.set(doc(db, memberPath(team, admin)), { name: admin, role: 'admin', active: true,
    joinedAt: serverTimestamp() });
  batch.set(indexDoc(db, admin, team), { joinedAt: serverTimestamp() });
  await assertFails(batch.commit());
});

test('an administrator cannot rename an existing workspace record', async () => {
  const admin = 'rename-admin';
  const { team, db } = await createWorkspace(admin);
  await assertFails(updateDoc(doc(db, 'workspaces', team), { name: 'Renamed' }));
});

test('an active member can update only their own display name', async () => {
  const admin = 'rename-self-admin';
  const member = 'rename-self-member';
  const { team } = await createWorkspace(admin);
  const memberDb = await addMember(team, admin, member, 'member');
  await updateDoc(doc(memberDb, memberPath(team, member)), { name: 'Taylor Rivera' });
  assert.equal((await getDoc(doc(memberDb, memberPath(team, member)))).data().name, 'Taylor Rivera');
  await assertFails(updateDoc(doc(memberDb, memberPath(team, member)), { name: '' }));
  await assertFails(updateDoc(doc(memberDb, memberPath(team, member)), { name: 'Taylor Rivera', role: 'admin' }));
  await assertFails(updateDoc(doc(memberDb, memberPath(team, member)), { name: 'Taylor Rivera 2', active: false }));
  const adminDb = context(admin);
  await assertFails(updateDoc(doc(adminDb, memberPath(team, member)), { name: 'Renamed by admin' }));
  await assertFails(updateDoc(doc(memberDb, memberPath(team, admin)), { name: 'Renamed admin' }));
  const outsider = 'rename-self-outsider';
  const outsiderDb = context(outsider);
  await assertFails(updateDoc(doc(outsiderDb, memberPath(team, member)), { name: 'Outsider' }));
});

for (const role of ['member', 'scout', 'viewer', 'mentor', 'coach']) {
  test(`an administrator can invite a ${role} who joins with the workspace code`, async () => {
    const admin = `admin-invite-${role}`;
    const member = `invited-${role}`;
    const { team } = await createWorkspace(admin);
    const memberDb = await addMember(team, admin, member, role);
    assert.equal((await getDoc(doc(memberDb, 'workspaces', team))).data().name, 'Edge Team');
    assert.equal((await getDoc(doc(memberDb, memberPath(team, member)))).data().role, role);
    const roster = await getDocs(collection(memberDb, 'workspaces', team, 'members'));
    assert.equal(roster.size, 2);
  });
}

for (const role of ['admin', 'owner', 'superadmin', '']) {
  test(`invitation creation rejects the privileged or invalid role "${role || 'empty'}"`, async () => {
    const admin = 'invite-bad-role';
    const { team, db } = await createWorkspace(admin);
    await assertFails(setDoc(doc(db, invitePath(team, 'x@example.test')), {
      role, active: true, invitedBy: admin, invitedAt: serverTimestamp()
    }));
  });
}

for (const role of ['member', 'scout', 'viewer']) {
  test(`a ${role} cannot create an invitation`, async () => {
    const admin = `admin-noinvite-${role}`;
    const member = `noinvite-${role}`;
    const { team } = await createWorkspace(admin);
    const memberDb = await addMember(team, admin, member, role);
    await assertFails(setDoc(doc(memberDb, invitePath(team, 'friend@example.test')), {
      role: 'member', active: true, invitedBy: member, invitedAt: serverTimestamp()
    }));
  });
}

for (const role of ['member', 'scout', 'viewer']) {
  test(`an invitation for another email cannot be accepted by a ${role} account`, async () => {
    const admin = `admin-wrongemail-${role}`;
    const { team, db } = await createWorkspace(admin);
    await setDoc(doc(db, invitePath(team, 'target@example.test')), {
      role, active: true, invitedBy: admin, invitedAt: serverTimestamp()
    });
    const attacker = `attacker-${role}`;
    const attackerDb = context(attacker);
    const batch = writeBatch(attackerDb);
    batch.set(doc(attackerDb, memberPath(team, attacker)), { name: attacker, role, active: true,
      joinedAt: serverTimestamp() });
    batch.set(indexDoc(attackerDb, attacker, team), { joinedAt: serverTimestamp() });
    batch.update(doc(attackerDb, invitePath(team, 'target@example.test')), {
      active: false, acceptedBy: attacker
    });
    await assertFails(batch.commit());
  });
}

test('a join attempt without an invitation is rejected', async () => {
  const admin = 'no-invite-admin';
  const { team } = await createWorkspace(admin);
  const stranger = 'no-invite-stranger';
  const strangerDb = context(stranger);
  const batch = writeBatch(strangerDb);
  batch.set(doc(strangerDb, memberPath(team, stranger)), { name: stranger, role: 'member', active: true,
    joinedAt: serverTimestamp() });
  batch.set(indexDoc(strangerDb, stranger, team), { joinedAt: serverTimestamp() });
  await assertFails(batch.commit());
});

test('an invitation acceptance without the membership index is rejected', async () => {
  const admin = 'index-admin';
  const { team, db } = await createWorkspace(admin);
  const member = 'index-missing';
  await setDoc(doc(db, invitePath(team, emailOf(member))), {
    role: 'member', active: true, invitedBy: admin, invitedAt: serverTimestamp()
  });
  const memberDb = context(member);
  const batch = writeBatch(memberDb);
  batch.set(doc(memberDb, memberPath(team, member)), { name: member, role: 'member', active: true,
    joinedAt: serverTimestamp() });
  batch.update(doc(memberDb, invitePath(team, emailOf(member))), {
    active: false, acceptedBy: member
  });
  await assertFails(batch.commit());
});

test('a member cannot accept an invitation with a different role than the invitation', async () => {
  const admin = 'role-admin';
  const { team, db } = await createWorkspace(admin);
  const member = 'role-mismatch';
  await setDoc(doc(db, invitePath(team, emailOf(member))), {
    role: 'viewer', active: true, invitedBy: admin, invitedAt: serverTimestamp()
  });
  const memberDb = context(member);
  const batch = writeBatch(memberDb);
  batch.set(doc(memberDb, memberPath(team, member)), { name: member, role: 'member', active: true,
    joinedAt: serverTimestamp() });
  batch.set(indexDoc(memberDb, member, team), { joinedAt: serverTimestamp() });
  batch.update(doc(memberDb, invitePath(team, emailOf(member))), {
    active: false, acceptedBy: member
  });
  await assertFails(batch.commit());
});

test('an inactive invitation cannot be accepted', async () => {
  const admin = 'inactive-admin';
  const { team } = await createWorkspace(admin);
  const member = 'inactive-member';
  await environment.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), invitePath(team, emailOf(member))), {
      role: 'member', active: false, invitedBy: admin, invitedAt: serverTimestamp()
    });
  });
  const memberDb = context(member);
  const batch = writeBatch(memberDb);
  batch.set(doc(memberDb, memberPath(team, member)), { name: member, role: 'member', active: true,
    joinedAt: serverTimestamp() });
  batch.set(indexDoc(memberDb, member, team), { joinedAt: serverTimestamp() });
  batch.update(doc(memberDb, invitePath(team, emailOf(member))), {
    active: false, acceptedBy: member
  });
  await assertFails(batch.commit());
});

test('an accepted invitation cannot be replayed a second time', async () => {
  const admin = 'replay-admin';
  const member = 'replay-member';
  const { team } = await createWorkspace(admin);
  const memberDb = await addMember(team, admin, member, 'member');
  const batch = writeBatch(memberDb);
  batch.update(doc(memberDb, invitePath(team, emailOf(member))), { acceptedBy: member });
  await assertFails(batch.commit());
});

for (const role of ['mentor', 'coach', 'member', 'scout', 'viewer']) {
  test(`an administrator can promote a ${role} to administrator`, async () => {
    const admin = `promote-admin-${role}`;
    const member = `promote-${role}`;
    const { team, db } = await createWorkspace(admin);
    if (role === 'mentor') await seedMember(team, member, role);
    else await addMember(team, admin, member, role);
    await updateDoc(doc(db, memberPath(team, member)), { role: 'admin' });
    assert.equal((await getDoc(doc(db, memberPath(team, member)))).data().role, 'admin');
  });
}

for (const role of ['mentor', 'coach', 'member']) {
  test(`a ${role} cannot promote another member to administrator`, async () => {
    const admin = `promoter-admin-${role}`;
    const actor = `promoter-${role}`;
    const target = `target-${role}`;
    const { team } = await createWorkspace(admin);
    const actorDb = role === 'mentor' ? await seedMember(team, actor, role)
      : await addMember(team, admin, actor, role);
    await addMember(team, admin, target, 'member');
    await assertFails(updateDoc(doc(actorDb, memberPath(team, target)), { role: 'admin' }));
  });
}

for (const role of ['member', 'scout', 'viewer', 'mentor', 'coach']) {
  test(`a coordinator can revoke a ${role} and the revoked account loses access`, async () => {
    const admin = `revoke-admin-${role}`;
    const member = `revoked-${role}`;
    const { team, db } = await createWorkspace(admin);
    const memberDb = await addMember(team, admin, member, role);
    await updateDoc(doc(db, memberPath(team, member)), { active: false, revokedAt: serverTimestamp() });
    await assertFails(getDoc(doc(memberDb, 'workspaces', team)));
    const key = id();
    await assertFails(setDoc(doc(memberDb, recordPath(team, 'task', key)), record({
      kind: 'task', key, actor: member,
      fields: { id: key, title: 'Revoked', status: 'todo', priority: 'low', tags: [], dateCreated: Date.now() }
    })));
  });
}

for (const role of ['admin']) {
  test(`a coordinator cannot revoke an ${role} through the ordinary revocation rule`, async () => {
    const admin = `revoke-high-admin-${role}`;
    const member = `revoke-high-${role}`;
    const { team, db } = await createWorkspace(admin);
    await seedMember(team, member, role);
    await assertFails(updateDoc(doc(db, memberPath(team, member)), { active: false, revokedAt: serverTimestamp() }));
  });
}

test('a team administrator cannot rename another member', async () => {
  const admin = 'rename-member-admin';
  const member = 'rename-member';
  const { team, db } = await createWorkspace(admin);
  await addMember(team, admin, member, 'member');
  await assertFails(updateDoc(doc(db, memberPath(team, member)), { name: 'Renamed' }));
});

test('two workspaces are isolated from each other for administrators and members', async () => {
  const adminA = 'iso-admin-a';
  const adminB = 'iso-admin-b';
  const memberA = 'iso-member-a';
  const a = await createWorkspace(adminA);
  const b = await createWorkspace(adminB);
  const memberDb = await addMember(a.team, adminA, memberA, 'member');
  await assertFails(getDoc(doc(a.db, 'workspaces', b.team)));
  await assertFails(getDocs(collection(a.db, 'workspaces', b.team, 'records')));
  await assertFails(getDoc(doc(a.db, 'workspaces', b.team, 'financeRecords', 'budget:' + id())));
  await assertFails(getDoc(doc(memberDb, 'workspaces', b.team)));
  await assertFails(getDoc(doc(memberDb, 'workspaces', b.team, 'members', adminB)));
  await assertFails(setDoc(doc(a.db, invitePath(b.team, 'x@example.test')), {
    role: 'member', active: true, invitedBy: adminA, invitedAt: serverTimestamp()
  }));
});

test('a large invited team can join, read the workspace and write their own records', async () => {
  const admin = 'large-team-admin';
  const { team, db } = await createWorkspace(admin, { name: 'Large Team', number: 7777 });
  const roles = ['member', 'scout', 'viewer', 'mentor'];
  const members = Array.from({ length: 16 }, (_, i) => `large-member-${i}`);
  const sessions = [];
  for (const [index, member] of members.entries()) {
    const role = roles[index % roles.length];
    const memberDb = role === 'mentor' ? await seedMember(team, member, role)
      : await addMember(team, admin, member, role);
    sessions.push({ member, role, db: memberDb });
  }
  const roster = await getDocs(query(collection(db, 'workspaces', team, 'members'), where('active', '==', true)));
  assert.equal(roster.size, 17);
  for (const session of sessions) {
    assert.equal((await getDoc(doc(session.db, 'workspaces', team))).data().number, 7777);
    if (session.role !== 'mentor') {
      await assertFails(getDoc(doc(session.db, 'workspaces', team, 'financeRecords', 'budget:' + id())));
    }
    if (session.role !== 'viewer') {
      const key = id();
      await setDoc(doc(session.db, recordPath(team, 'task', key)), record({
        kind: 'task', key, actor: session.member,
        fields: { id: key, title: 'Bulk task ' + session.member, status: 'todo', priority: 'low', tags: [], dateCreated: Date.now() }
      }));
    }
  }
});

test('two independent workspaces can both create their own finance records', async () => {
  const adminA = 'two-team-admin-a';
  const adminB = 'two-team-admin-b';
  const a = await createWorkspace(adminA, { name: 'Team A', number: 111 });
  const b = await createWorkspace(adminB, { name: 'Team B', number: 222 });
  const keyA = id();
  const keyB = id();
  await seedFinance(a.team, adminA, 'budget', keyA, budgetFields(keyA));
  await seedFinance(b.team, adminB, 'budget', keyB, budgetFields(keyB));
  assert.equal((await getDocs(collection(a.db, 'workspaces', a.team, 'financeRecords'))).size, 1);
  assert.equal((await getDocs(collection(b.db, 'workspaces', b.team, 'financeRecords'))).size, 1);
  await assertFails(getDocs(collection(a.db, 'workspaces', b.team, 'financeRecords')));
});

// ---------------------------------------------------------------------------
// Finance read boundary
// ---------------------------------------------------------------------------

for (const role of ['member', 'scout', 'viewer']) {
  for (const [kind, makeFields] of [
    ['budget', (key, uid) => budgetFields(key)],
    ['financeEntry', (key, uid) => entryFields(key, uid)],
    ['purchase', (key, uid) => purchaseFields(key, uid)]
  ]) {
    test(`a ${role} cannot read a ${kind} document`, async () => {
      const slug = kind.toLowerCase();
      const admin = `${role}-read-admin-${slug}`;
      const member = `${role}-read-member-${slug}`;
      const { team } = await createWorkspace(admin);
      const key = id();
      const seeded = await seedFinance(team, admin, kind, key, makeFields(key, admin));
      const memberDb = await addMember(team, admin, member, role);
      await assertFails(getDoc(doc(memberDb, seeded.path)));
      await assertFails(getDocs(collection(memberDb, 'workspaces', team, 'financeRecords')));
    });

    test(`a ${role} cannot create a ${kind} document`, async () => {
      const slug = kind.toLowerCase();
      const admin = `${role}-create-admin-${slug}`;
      const member = `${role}-create-member-${slug}`;
      const { team } = await createWorkspace(admin);
      const memberDb = await addMember(team, admin, member, role);
      const key = id();
      await assertFails(setDoc(doc(memberDb, financePath(team, kind, key)), record({
        kind, key, actor: member, fields: makeFields(key, member)
      })));
    });
  }
}

for (const kind of ['budget', 'financeEntry', 'purchase']) {
  test(`an outsider cannot read or list ${kind} finance records`, async () => {
    const admin = `outsider-admin-${kind}`;
    const outsider = `outsider-user-${kind}`;
    const { team } = await createWorkspace(admin);
    const key = id();
    const fields = kind === 'budget' ? budgetFields(key) : kind === 'financeEntry'
      ? entryFields(key, admin) : purchaseFields(key, admin);
    await seedFinance(team, admin, kind, key, fields);
    const outsiderDb = context(outsider);
    await assertFails(getDoc(doc(outsiderDb, financePath(team, kind, key))));
    await assertFails(getDocs(collection(outsiderDb, 'workspaces', team, 'financeRecords')));
  });
}

for (const role of ['admin', 'mentor']) {
  for (const kind of ['budget', 'financeEntry', 'purchase']) {
    test(`a ${role} can read ${kind} finance records`, async () => {
      const admin = `coord-reader-admin-${role}-${kind}`;
      const other = `coord-reader-${role}-${kind}`;
      const { team, db } = await createWorkspace(admin);
      const readerDb = role === 'admin' ? db : await seedMember(team, other, 'mentor');
      const key = id();
      const fields = kind === 'budget' ? budgetFields(key) : kind === 'financeEntry'
        ? entryFields(key, admin) : purchaseFields(key, admin);
      const seeded = await seedFinance(team, admin, kind, key, fields);
      const snap = await getDoc(doc(readerDb, seeded.path));
      assert.equal(snap.exists(), true);
      const all = await getDocs(collection(readerDb, 'workspaces', team, 'financeRecords'));
      assert.equal(all.size, 1);
    });
  }
}

for (const kind of ['budget', 'financeEntry', 'purchase']) {
  test(`a ${kind} cannot be written into the team-readable records collection`, async () => {
    const admin = `legacy-admin-${kind}`;
    const { team, db } = await createWorkspace(admin);
    const key = id();
    const fields = kind === 'budget' ? budgetFields(key) : kind === 'financeEntry'
      ? entryFields(key, admin) : purchaseFields(key, admin);
    await assertFails(setDoc(doc(db, recordPath(team, kind, key)), record({
      kind, key, actor: admin, fields
    })));
  });
}

const invalidEntryCases = [
  ['zero amount', (key, uid) => ({ ...entryFields(key, uid), amountCents: 0 })],
  ['negative amount', (key, uid) => ({ ...entryFields(key, uid), amountCents: -1 })],
  ['amount above maximum', (key, uid) => ({ ...entryFields(key, uid), amountCents: 100000001 })],
  ['fractional amount', (key, uid) => ({ ...entryFields(key, uid), amountCents: 10.5 })],
  ['paid above amount', (key, uid) => ({ ...entryFields(key, uid), paidCents: 10001 })],
  ['negative paid amount', (key, uid) => ({ ...entryFields(key, uid), paidCents: -1 })],
  ['paid status with zero paid', (key, uid) => ({ ...entryFields(key, uid), status: 'paid', paidCents: 0, approvedBy: uid })],
  ['income marked approved', (key, uid) => ({ ...entryFields(key, uid), kind: 'income', status: 'approved', approvedBy: uid })],
  ['expense marked received', (key, uid) => ({ ...entryFields(key, uid), status: 'received', approvedBy: uid })],
  ['unknown kind', (key, uid) => ({ ...entryFields(key, uid), kind: 'transfer' })],
  ['unknown status', (key, uid) => ({ ...entryFields(key, uid), status: 'pending' })],
  ['season below 2019', (key, uid) => ({ ...entryFields(key, uid), season: 2018 })],
  ['season above 2100', (key, uid) => ({ ...entryFields(key, uid), season: 2101 })],
  ['invalid category identifier', (key, uid) => ({ ...entryFields(key, uid), categoryID: 'not-a-uuid' })],
  ['requestedBy mismatch', (key, uid) => ({ ...entryFields(key, uid), requestedBy: 'another-user' })],
  ['pre-seeded approver on submitted', (key, uid) => ({ ...entryFields(key, uid), approvedBy: 'mentor' })],
  ['unknown field', (key, uid) => ({ ...entryFields(key, uid), receiptURL: 'https://example.test/r' })],
  ['vendor too long', (key, uid) => ({ ...entryFields(key, uid), vendor: 'v'.repeat(121) })],
  ['purpose too long', (key, uid) => ({ ...entryFields(key, uid), purpose: 'p'.repeat(301) })],
  ['date is not a number', (key, uid) => ({ ...entryFields(key, uid), date: 'yesterday' })],
  ['requestedBy omitted', (key, uid) => { const f = entryFields(key, uid); delete f.requestedBy; return f; }]
];
for (const [label, make] of invalidEntryCases) {
  test(`finance entry rejects ${label}`, async () => {
    const admin = `invalid-entry-${label.replace(/[^a-z0-9]+/gi, '-').toLowerCase()}`;
    const { team, db } = await createWorkspace(admin);
    const key = id();
    await assertFails(setDoc(doc(db, financePath(team, 'financeEntry', key)), record({
      kind: 'financeEntry', key, actor: admin, fields: make(key, admin)
    })));
  });
}

const invalidBudgetCases = [
  ['empty name', (key) => budgetFields(key, { name: '' })],
  ['name over 80 characters', (key) => budgetFields(key, { name: 'b'.repeat(81) })],
  ['negative planned amount', (key) => budgetFields(key, { plannedCents: -1 })],
  ['planned amount above maximum', (key) => budgetFields(key, { plannedCents: 100000001 })],
  ['season below 2019', (key) => budgetFields(key, { season: 2018 })],
  ['season above 2100', (key) => budgetFields(key, { season: 2101 })],
  ['mismatched document id', (key) => ({ ...budgetFields(key), id: id() })],
  ['unknown field', (key) => ({ ...budgetFields(key), notes: 'hidden' })],
  ['fractional planned amount', (key) => budgetFields(key, { plannedCents: 10.5 })]
];
for (const [label, make] of invalidBudgetCases) {
  test(`budget category rejects ${label}`, async () => {
    const admin = `invalid-budget-${label.replace(/[^a-z0-9]+/gi, '-').toLowerCase()}`;
    const { team, db } = await createWorkspace(admin);
    const key = id();
    await assertFails(setDoc(doc(db, financePath(team, 'budget', key)), record({
      kind: 'budget', key, actor: admin, fields: make(key)
    })));
  });
}

const invalidPurchaseCases = [
  ['empty title', (key, uid) => purchaseFields(key, uid, { title: '' })],
  ['title over 200 characters', (key, uid) => purchaseFields(key, uid, { title: 't'.repeat(201) })],
  ['zero estimate', (key, uid) => purchaseFields(key, uid, { estimatedCents: 0 })],
  ['negative estimate', (key, uid) => purchaseFields(key, uid, { estimatedCents: -1 })],
  ['estimate above maximum', (key, uid) => purchaseFields(key, uid, { estimatedCents: 100000001 })],
  ['unknown status', (key, uid) => purchaseFields(key, uid, { status: 'shipped' })],
  ['approved without approver', (key, uid) => purchaseFields(key, uid, { status: 'approved' })],
  ['pre-seeded approver on submitted', (key, uid) => purchaseFields(key, uid, { approvedBy: uid })],
  ['expense link on submitted request', (key, uid) => purchaseFields(key, uid, { expenseID: id() })],
  ['expense link on approved request', (key, uid) => purchaseFields(key, uid, { status: 'approved', approvedBy: uid, expenseID: id() })],
  ['invalid expense identifier', (key, uid) => purchaseFields(key, uid, { status: 'received', approvedBy: uid, expenseID: 'nope' })],
  ['invalid category identifier', (key, uid) => purchaseFields(key, uid, { categoryID: 'nope' })],
  ['requestedBy mismatch', (key, uid) => purchaseFields(key, uid, { requestedBy: 'other-user' })],
  ['unknown field', (key, uid) => purchaseFields(key, uid, { orderNumber: 'PO-1' })],
  ['notes over 2000 characters', (key, uid) => purchaseFields(key, uid, { notes: 'n'.repeat(2001) })]
];
for (const [label, make] of invalidPurchaseCases) {
  test(`purchase request rejects ${label}`, async () => {
    const admin = `invalid-purchase-${label.replace(/[^a-z0-9]+/gi, '-').toLowerCase()}`;
    const { team, db } = await createWorkspace(admin);
    const key = id();
    await assertFails(setDoc(doc(db, financePath(team, 'purchase', key)), record({
      kind: 'purchase', key, actor: admin, fields: make(key, admin)
    })));
  });
}

test('finance approver must be the acting coordinator or another real coordinator', async () => {
  const admin = 'approver-admin';
  const other = 'approver-outsider';
  const { team, db } = await createWorkspace(admin);
  const key = id();
  await assertFails(setDoc(doc(db, financePath(team, 'financeEntry', key)), record({
    kind: 'financeEntry', key, actor: admin,
    fields: entryFields(key, admin, { status: 'approved', approvedBy: other })
  })));
});

test('a second coordinator can post payment while preserving the original approver', async () => {
  const admin = 'second-pay-admin';
  const mentor = 'second-pay-mentor';
  const { team } = await createWorkspace(admin);
  const mentorDb = await seedMember(team, mentor, 'mentor');
  const key = id();
  const base = entryFields(key, admin, { paidCents: 6000 });
  const submitted = await seedFinance(team, admin, 'financeEntry', key, base);
  const approved = record({ kind: 'financeEntry', key, actor: admin, prior: submitted.value.revision,
    fields: { ...base, status: 'approved', approvedBy: admin } });
  await setDoc(doc(submitted.db, submitted.path), approved);
  const paid = record({ kind: 'financeEntry', key, actor: mentor, author: admin,
    prior: approved.revision, fields: { ...base, status: 'paid', approvedBy: admin } });
  await setDoc(doc(mentorDb, financePath(team, 'financeEntry', key)), paid);
  const final = await getDoc(doc(mentorDb, financePath(team, 'financeEntry', key)));
  assert.equal(final.data().data.status, 'paid');
  assert.equal(final.data().data.approvedBy, admin);
});

test('a coordinator cannot forge a non-coordinator approver during payment', async () => {
  const admin = 'forge-approver-admin';
  const mentor = 'forge-approver-mentor';
  const { team } = await createWorkspace(admin);
  const mentorDb = await seedMember(team, mentor, 'mentor');
  const key = id();
  const base = entryFields(key, admin, { paidCents: 6000 });
  const submitted = await seedFinance(team, admin, 'financeEntry', key, base);
  const approved = record({ kind: 'financeEntry', key, actor: admin, prior: submitted.value.revision,
    fields: { ...base, status: 'approved', approvedBy: admin } });
  await setDoc(doc(submitted.db, submitted.path), approved);
  await assertFails(setDoc(doc(mentorDb, financePath(team, 'financeEntry', key)),
    record({ kind: 'financeEntry', key, actor: mentor, author: admin, prior: approved.revision,
      fields: { ...base, status: 'paid', approvedBy: 'ghost-user' } })));
});

test('finance updates require the exact prior revision', async () => {
  const admin = 'stale-admin';
  const { team } = await createWorkspace(admin);
  const key = id();
  const base = entryFields(key, admin);
  const seeded = await seedFinance(team, admin, 'financeEntry', key, base);
  await setDoc(doc(seeded.db, seeded.path), record({ kind: 'financeEntry', key, actor: admin,
    prior: seeded.value.revision, fields: { ...base, purpose: 'First edit' } }));
  await assertFails(setDoc(doc(seeded.db, seeded.path), record({ kind: 'financeEntry', key, actor: admin,
    prior: seeded.value.revision, fields: { ...base, purpose: 'Stale edit' } })));
});

test('finance updates reject a revision equal to the current revision', async () => {
  const admin = 'same-revision-admin';
  const { team } = await createWorkspace(admin);
  const key = id();
  const base = entryFields(key, admin);
  const seeded = await seedFinance(team, admin, 'financeEntry', key, base);
  await assertFails(setDoc(doc(seeded.db, seeded.path), record({ kind: 'financeEntry', key, actor: admin,
    prior: seeded.value.revision, revision: seeded.value.revision, fields: base })));
});

test('finance records reject re-creation under a different finance kind at the same key', async () => {
  const admin = 'kind-change-admin';
  const { team } = await createWorkspace(admin);
  const key = id();
  const base = budgetFields(key);
  const seeded = await seedFinance(team, admin, 'budget', key, base);
  await assertFails(setDoc(doc(seeded.db, financePath(team, 'purchase', key)), record({
    kind: 'purchase', key, actor: admin, prior: seeded.value.revision,
    fields: purchaseFields(key, admin)
  })));
});

test('a coordinator can tombstone a finance record and read the tombstone', async () => {
  const admin = 'tombstone-admin';
  const { team, db } = await createWorkspace(admin);
  const key = id();
  const base = budgetFields(key);
  const seeded = await seedFinance(team, admin, 'budget', key, base);
  const removed = record({ kind: 'budget', key, actor: admin, prior: seeded.value.revision,
    fields: base, deleted: true });
  await setDoc(doc(db, financePath(team, 'budget', key)), removed);
  const snap = await getDoc(doc(db, financePath(team, 'budget', key)));
  assert.equal(snap.data().deleted, true);
});

test('role demotion is restricted and only active coordinators can read finance', async () => {
  const admin = 'demote-admin';
  const mentor = 'demote-mentor';
  const { team, db } = await createWorkspace(admin);
  const mentorDb = await seedMember(team, mentor, 'mentor');
  const key = id();
  const seeded = await seedFinance(team, admin, 'budget', key, budgetFields(key));
  assert.equal((await getDoc(doc(mentorDb, seeded.path))).exists(), true);
  await assertFails(updateDoc(doc(db, memberPath(team, mentor)), { role: 'member' }));
  const promoted = 'demote-promoted';
  const promotedDb = await addMember(team, admin, promoted, 'member');
  await assertFails(getDoc(doc(promotedDb, seeded.path)));
  await updateDoc(doc(db, memberPath(team, promoted)), { role: 'admin' });
  assert.equal((await getDoc(doc(promotedDb, seeded.path))).exists(), true);
});

test('a coordinator who leaves loses all workspace and finance reads', async () => {
  const admin = 'revoke-coord-admin';
  const mentor = 'revoke-coord-mentor';
  const { team } = await createWorkspace(admin);
  const mentorDb = await seedMember(team, mentor, 'mentor');
  const key = id();
  const seeded = await seedFinance(team, admin, 'budget', key, budgetFields(key));
  await getDoc(doc(mentorDb, seeded.path));
  await updateDoc(doc(mentorDb, memberPath(team, mentor)), { active: false, role: 'member', revokedAt: serverTimestamp() });
  await assertFails(getDoc(doc(mentorDb, seeded.path)));
  await assertFails(getDoc(doc(mentorDb, 'workspaces', team)));
});

// ---------------------------------------------------------------------------
// Part plan, meetings, season and other collaboration rules
// ---------------------------------------------------------------------------

for (const role of ['member', 'scout']) {
  test(`a ${role} can create a part plan line`, async () => {
    const admin = `part-admin-${role}`;
    const member = `part-${role}`;
    const { team } = await createWorkspace(admin);
    const memberDb = await addMember(team, admin, member, role);
    const key = id();
    await setDoc(doc(memberDb, recordPath(team, 'bomLine', key)), record({
      kind: 'bomLine', key, actor: member, fields: partFields(key)
    }));
    assert.equal((await getDoc(doc(memberDb, recordPath(team, 'bomLine', key)))).data().data.requiredCount, 4);
  });
}

test('a viewer can read a part plan line but cannot change it', async () => {
  const admin = 'part-viewer-admin';
  const viewer = 'part-viewer';
  const { team, db } = await createWorkspace(admin);
  const viewerDb = await addMember(team, admin, viewer, 'viewer');
  const key = id();
  const fields = partFields(key);
  const first = record({ kind: 'bomLine', key, actor: admin, fields });
  await setDoc(doc(db, recordPath(team, 'bomLine', key)), first);
  assert.equal((await getDoc(doc(viewerDb, recordPath(team, 'bomLine', key)))).data().data.partName, fields.partName);
  await assertFails(setDoc(doc(viewerDb, recordPath(team, 'bomLine', key)), record({
    kind: 'bomLine', key, actor: viewer, prior: first.revision, fields: { ...fields, requiredCount: 5 }
  })));
});

test('an outsider cannot read a part plan line', async () => {
  const admin = 'part-outside-admin';
  const { team, db } = await createWorkspace(admin);
  const key = id();
  await setDoc(doc(db, recordPath(team, 'bomLine', key)), record({
    kind: 'bomLine', key, actor: admin, fields: partFields(key)
  }));
  await assertFails(getDoc(doc(context('part-outsider'), recordPath(team, 'bomLine', key))));
});

for (const [label, overrides] of [
  ['negative required count', { requiredCount: -1 }],
  ['negative on-hand count', { onHandCount: -1 }],
  ['required count above 99999', { requiredCount: 100000 }],
  ['negative unit cost', { unitCents: -1 }],
  ['unit cost above maximum', { unitCents: 100000001 }],
  ['empty part name', { partName: '' }]
]) {
  test(`part plan rejects ${label}`, async () => {
    const admin = `part-invalid-${label.replace(/[^a-z0-9]+/gi, '-').toLowerCase()}`;
    const { team, db } = await createWorkspace(admin);
    const key = id();
    await assertFails(setDoc(doc(db, recordPath(team, 'bomLine', key)), record({
      kind: 'bomLine', key, actor: admin, fields: partFields(key, overrides)
    })));
  });
}

for (const role of ['member', 'scout', 'viewer']) {
  test(`a ${role} cannot create meeting minutes`, async () => {
    const admin = `meeting-admin-${role}`;
    const member = `meeting-${role}`;
    const { team } = await createWorkspace(admin);
    const memberDb = await addMember(team, admin, member, role);
    const key = id();
    await assertFails(setDoc(doc(memberDb, recordPath(team, 'meeting', key)), record({
      kind: 'meeting', key, actor: member, fields: meetingFields(key)
    })));
  });
}

test('a mentor can create meeting minutes that a member can read', async () => {
  const admin = 'meeting-mentor-admin';
  const mentor = 'meeting-mentor';
  const member = 'meeting-reader';
  const { team } = await createWorkspace(admin);
  const mentorDb = await seedMember(team, mentor, 'mentor');
  const memberDb = await addMember(team, admin, member, 'member');
  const key = id();
  await setDoc(doc(mentorDb, recordPath(team, 'meeting', key)), record({
    kind: 'meeting', key, actor: mentor, fields: meetingFields(key, { attendance: [member] })
  }));
  assert.equal((await getDoc(doc(memberDb, recordPath(team, 'meeting', key)))).data().data.attendance[0], member);
});

test('meeting minutes reject more than 200 attendance entries', async () => {
  const admin = 'meeting-big-admin';
  const { team, db } = await createWorkspace(admin);
  const key = id();
  await assertFails(setDoc(doc(db, recordPath(team, 'meeting', key)), record({
    kind: 'meeting', key, actor: admin, fields: meetingFields(key, {
      attendance: Array.from({ length: 201 }, (_, i) => `member-${i}`)
    })
  })));
});

test('meeting minutes reject unknown fields', async () => {
  const admin = 'meeting-field-admin';
  const { team, db } = await createWorkspace(admin);
  const key = id();
  await assertFails(setDoc(doc(db, recordPath(team, 'meeting', key)), record({
    kind: 'meeting', key, actor: admin, fields: meetingFields(key, { location: 'Room 101' })
  })));
});

test('a member cannot update a meeting created by a coordinator', async () => {
  const admin = 'meeting-update-admin';
  const member = 'meeting-update-member';
  const { team, db } = await createWorkspace(admin);
  const memberDb = await addMember(team, admin, member, 'member');
  const key = id();
  const fields = meetingFields(key);
  const first = record({ kind: 'meeting', key, actor: admin, fields });
  await setDoc(doc(db, recordPath(team, 'meeting', key)), first);
  await assertFails(setDoc(doc(memberDb, recordPath(team, 'meeting', key)), record({
    kind: 'meeting', key, actor: member, prior: first.revision, fields: { ...fields, notes: 'Tampered' }
  })));
});

test('an outsider cannot read meeting minutes', async () => {
  const admin = 'meeting-out-admin';
  const { team, db } = await createWorkspace(admin);
  const key = id();
  await setDoc(doc(db, recordPath(team, 'meeting', key)), record({
    kind: 'meeting', key, actor: admin, fields: meetingFields(key)
  }));
  await assertFails(getDoc(doc(context('meeting-outsider'), recordPath(team, 'meeting', key))));
});

test('season rollover requires a coordinator and an atomic history write', async () => {
  const admin = 'season-admin';
  const member = 'season-member';
  const { team, db } = await createWorkspace(admin);
  const memberDb = await addMember(team, admin, member, 'member');
  const settings = `workspaces/${team}/settings/season`;
  const fields = { active: 2027, previous: 2026, actor: admin, updatedAt: serverTimestamp() };
  await assertFails(setDoc(doc(memberDb, settings), fields));
  await assertFails(setDoc(doc(db, settings), fields));
  const batch = writeBatch(db);
  batch.set(doc(db, settings), fields);
  batch.set(doc(db, `workspaces/${team}/seasonHistory/2027`), fields);
  await batch.commit();
  assert.equal((await getDoc(doc(memberDb, settings))).data().active, 2027);
  await assertFails(getDoc(doc(memberDb, `workspaces/${team}/seasonHistory/2027`)));
});

test('a task cannot be assigned to an inactive member', async () => {
  const admin = 'assign-admin';
  const member = 'assign-member';
  const { team, db } = await createWorkspace(admin);
  await addMember(team, admin, member, 'member');
  await updateDoc(doc(db, memberPath(team, member)), { active: false, revokedAt: serverTimestamp() });
  const key = id();
  await assertFails(setDoc(doc(db, recordPath(team, 'task', key)), record({
    kind: 'task', key, actor: admin,
    fields: { id: key, title: 'Orphan task', assignedToID: member, status: 'todo', priority: 'medium', tags: [], dateCreated: Date.now() }
  })));
});

test('a viewer cannot post chat while a scout can post under their own identity', async () => {
  const admin = 'chat-admin';
  const viewer = 'chat-viewer';
  const scout = 'chat-scout';
  const { team, db } = await createWorkspace(admin);
  const viewerDb = await addMember(team, admin, viewer, 'viewer');
  const scoutDb = await addMember(team, admin, scout, 'scout');
  const key = id();
  await assertFails(setDoc(doc(viewerDb, `workspaces/${team}/messages/${key}`), {
    text: 'No write', sender: viewer, createdAt: serverTimestamp()
  }));
  await setDoc(doc(scoutDb, `workspaces/${team}/messages/${key}`), {
    text: 'Scout update', sender: scout, createdAt: serverTimestamp()
  });
  assert.equal((await getDoc(doc(db, `workspaces/${team}/messages/${key}`))).data().text, 'Scout update');
  await assertFails(setDoc(doc(scoutDb, `workspaces/${team}/messages/${id()}`), {
    text: 'Forged sender', sender: admin, createdAt: serverTimestamp()
  }));
});

test('only a coordinator can post an announcement', async () => {
  const admin = 'announce-admin';
  const member = 'announce-member';
  const { team, db } = await createWorkspace(admin);
  const memberDb = await addMember(team, admin, member, 'member');
  const key = id();
  await assertFails(setDoc(doc(memberDb, `workspaces/${team}/announcements/${key}`), {
    text: 'No', sender: member, createdAt: serverTimestamp()
  }));
  await setDoc(doc(db, `workspaces/${team}/announcements/${key}`), {
    text: 'Yes', sender: admin, createdAt: serverTimestamp()
  });
  assert.equal((await getDoc(doc(memberDb, `workspaces/${team}/announcements/${key}`))).data().text, 'Yes');
});

// ---------------------------------------------------------------------------
// Restore path for finance records
// ---------------------------------------------------------------------------

test('workspace restore sends finance kinds to financeRecords and keeps other kinds in records', async () => {
  const admin = 'restore-admin';
  const taskKey = id();
  const entryKey = id();
  const budgetKey = id();
  const purchaseKey = id();
  const makeRow = (kind, key, data) => ({ id: `${kind}:${key}`, kind, key, revision: id(),
    author: admin, actor: admin, data });
  const archive = {
    format: 'Wild Circuits Team Hub workspace', schemaVersion: 1, workspace: 'restore-source',
    teamNumber: 12345,
    records: [
      makeRow('task', taskKey, { id: taskKey, title: 'Restore task', status: 'todo', priority: 'low' }),
      makeRow('budget', budgetKey, budgetFields(budgetKey)),
      makeRow('financeEntry', entryKey, entryFields(entryKey, admin)),
      makeRow('purchase', purchaseKey, purchaseFields(purchaseKey, admin))
    ]
  };
  const target = nextTeam('restore-target');
  await environment.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'workspaces', target), { name: 'Restore target', number: 12345 });
    const preview = await restoreWorkspace(db, archive, target);
    assert.equal(preview.new, 4);
    assert.equal(preview.written, 0);
    assert.equal((await getDoc(doc(db, 'workspaces', target, 'records', `task:${taskKey}`))).exists(), false);
    const result = await restoreWorkspace(db, archive, target, true);
    assert.equal(result.written, 4);
    assert.equal((await getDoc(doc(db, 'workspaces', target, 'records', `task:${taskKey}`))).exists(), true);
    assert.equal((await getDoc(doc(db, 'workspaces', target, 'financeRecords', `budget:${budgetKey}`))).exists(), true);
    assert.equal((await getDoc(doc(db, 'workspaces', target, 'financeRecords', `financeEntry:${entryKey}`))).exists(), true);
    assert.equal((await getDoc(doc(db, 'workspaces', target, 'financeRecords', `purchase:${purchaseKey}`))).exists(), true);
    assert.equal((await getDoc(doc(db, 'workspaces', target, 'records', `purchase:${purchaseKey}`))).exists(), false);
    assert.equal((await restoreWorkspace(db, archive, target, true)).alreadyRestored, 4);
    const conflictArchive = { ...archive, records: archive.records.map((row) =>
      row.kind === 'purchase' ? { ...row, revision: id() } : row) };
    const conflict = await restoreWorkspace(db, conflictArchive, target, true);
    assert.equal(conflict.conflicts, 1);
    assert.equal(conflict.written, 0);
    assert.equal((await getDoc(doc(db, 'workspaces', target, 'financeRecords', `purchase:${purchaseKey}`)))
      .data().revision, archive.records.find((row) => row.kind === 'purchase').revision);
  });
});

// ---------------------------------------------------------------------------
// Real Auth emulator Google sessions
// ---------------------------------------------------------------------------

async function googleSession(name, email) {
  const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
  const firestoreHost = process.env.FIRESTORE_EMULATOR_HOST;
  assert.ok(authHost && firestoreHost, 'Run this test with both Firebase emulators');
  const app = initializeApp({ projectId: PROJECT, apiKey: 'demo-emulator-key' }, name);
  const auth = getAuth(app);
  connectAuthEmulator(auth, 'http://' + authHost, { disableWarnings: true });
  const credential = GoogleAuthProvider.credential(JSON.stringify({
    sub: name, email, email_verified: true, name
  }));
  const result = await signInWithCredential(auth, credential);
  const token = await result.user.getIdTokenResult();
  assert.equal(token.signInProvider, 'google.com');
  assert.equal(token.claims.email_verified, true);
  const db = getFirestore(app);
  const [host, port] = firestoreHost.split(':');
  connectFirestoreEmulator(db, host, Number(port));
  return { app, db, uid: result.user.uid };
}

test('real Google Auth sessions can create a team, invite a member and join with the workspace code', async () => {
  const admin = await googleSession('edge-google-admin', 'edge-google-admin@example.test');
  const member = await googleSession('edge-google-member', 'edge-google-member@example.test');
  try {
    const team = nextTeam('google');
    const batch = writeBatch(admin.db);
    batch.set(doc(admin.db, 'workspaces', team), { name: 'Google Team', number: 8080,
      createdBy: admin.uid, createdAt: serverTimestamp() });
    batch.set(doc(admin.db, memberPath(team, admin.uid)), { name: 'edge-google-admin', role: 'admin',
      active: true, joinedAt: serverTimestamp() });
    batch.set(indexDoc(admin.db, admin.uid, team), { joinedAt: serverTimestamp() });
    await batch.commit();
    await setDoc(doc(admin.db, invitePath(team, 'edge-google-member@example.test')), {
      role: 'member', active: true, invitedBy: admin.uid, invitedAt: serverTimestamp()
    });
    const join = writeBatch(member.db);
    join.set(doc(member.db, memberPath(team, member.uid)), { name: 'edge-google-member', role: 'member',
      active: true, joinedAt: serverTimestamp() });
    join.set(indexDoc(member.db, member.uid, team), { joinedAt: serverTimestamp() });
    join.update(doc(member.db, invitePath(team, 'edge-google-member@example.test')), {
      active: false, acceptedBy: member.uid
    });
    await join.commit();
    assert.equal((await getDoc(doc(member.db, 'workspaces', team))).data().number, 8080);
    assert.equal((await getDoc(doc(member.db, memberPath(team, member.uid)))).data().role, 'member');
    await assertFails(getDocs(collection(member.db, 'workspaces', team, 'financeRecords')));
    const key = id();
    await setDoc(doc(admin.db, financePath(team, 'budget', key)), record({
      kind: 'budget', key, actor: admin.uid, fields: budgetFields(key)
    }));
    assert.equal((await getDoc(doc(admin.db, financePath(team, 'budget', key)))).data().data.plannedCents, 50000);
    await assertFails(getDoc(doc(member.db, financePath(team, 'budget', key))));
  } finally {
    await Promise.all([deleteApp(admin.app), deleteApp(member.app)]);
  }
});

async function passwordSession(name, email) {
  const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
  const firestoreHost = process.env.FIRESTORE_EMULATOR_HOST;
  assert.ok(authHost && firestoreHost, 'Run this test with both Firebase emulators');
  const app = initializeApp({ projectId: PROJECT, apiKey: 'demo-emulator-key' }, name + '-' + id());
  const auth = getAuth(app);
  connectAuthEmulator(auth, 'http://' + authHost, { disableWarnings: true });
  const result = await createUserWithEmailAndPassword(auth, email, 'emulator-example-only');
  const db = getFirestore(app);
  const [host, port] = firestoreHost.split(':');
  connectFirestoreEmulator(db, host, Number(port));
  return { app, auth, db, user: result.user, uid: result.user.uid, email };
}

async function verifyPasswordSession(session) {
  await sendEmailVerification(session.user);
  const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
  const response = await fetch(`http://${authHost}/emulator/v1/projects/${PROJECT}/oobCodes`);
  assert.equal(response.ok, true);
  const { oobCodes } = await response.json();
  const action = oobCodes.find((item) => item.email.toLowerCase() === session.email.toLowerCase()
    && item.requestType === 'VERIFY_EMAIL');
  assert.ok(action, 'verification email was not queued for ' + session.email);
  await applyActionCode(session.auth, action.oobCode);
  await session.user.reload();
  const token = await session.user.getIdTokenResult(true);
  assert.equal(token.claims.email_verified, true);
  return token;
}

test('real email/password accounts can create a team, join by invite, and rejoin after revocation', async () => {
  const suffix = id().slice(0, 8).toLowerCase();
  const adminEmail = `edge-email-admin-${suffix}@example.test`;
  const memberEmail = `edge-email-member-${suffix}@example.test`;
  const admin = await passwordSession('edge-email-admin', adminEmail);
  const member = await passwordSession('edge-email-member', memberEmail);
  try {
    const adminToken = await verifyPasswordSession(admin);
    assert.equal(adminToken.signInProvider, 'password');
    const team = nextTeam('email');

    // Same writes as AuthenticationViewModel.createTeam, using the email token's default name.
    const creation = writeBatch(admin.db);
    creation.set(doc(admin.db, 'workspaces', team), { name: 'Email Team', number: 4242,
      createdBy: admin.uid, createdAt: serverTimestamp() });
    creation.set(doc(admin.db, memberPath(team, admin.uid)), { name: 'Team member', role: 'admin',
      active: true, joinedAt: serverTimestamp() });
    creation.set(indexDoc(admin.db, admin.uid, team), { joinedAt: serverTimestamp() });
    await creation.commit();
    await setDoc(doc(admin.db, invitePath(team, memberEmail)), {
      role: 'member', active: true, invitedBy: admin.uid, invitedAt: serverTimestamp()
    });

    // The same batch as AuthenticationViewModel.acceptInvite is denied before verification.
    const unverified = writeBatch(member.db);
    unverified.set(doc(member.db, memberPath(team, member.uid)), { name: 'Team member', role: 'member',
      active: true, joinedAt: serverTimestamp() });
    unverified.set(indexDoc(member.db, member.uid, team), { joinedAt: serverTimestamp() });
    unverified.update(doc(member.db, invitePath(team, memberEmail)), { active: false, acceptedBy: member.uid });
    await assertFails(unverified.commit());
    const unverifiedToken = await member.user.getIdTokenResult();
    assert.equal(unverifiedToken.claims.email_verified, false);

    const memberToken = await verifyPasswordSession(member);
    assert.equal(memberToken.claims.name, undefined);
    const join = writeBatch(member.db);
    join.set(doc(member.db, memberPath(team, member.uid)), { name: 'Team member', role: 'member',
      active: true, joinedAt: serverTimestamp() });
    join.set(indexDoc(member.db, member.uid, team), { joinedAt: serverTimestamp() });
    join.update(doc(member.db, invitePath(team, memberEmail)), { active: false, acceptedBy: member.uid });
    await join.commit();
    assert.equal((await getDoc(doc(member.db, 'workspaces', team))).data().name, 'Email Team');
    assert.equal((await getDoc(doc(member.db, memberPath(team, member.uid)))).data().role, 'member');
    const consumed = await getDoc(doc(member.db, invitePath(team, memberEmail)));
    assert.equal(consumed.data().active, false);
    assert.equal(consumed.data().acceptedBy, member.uid);
    assert.equal((await getDocs(query(collection(admin.db, 'workspaces', team, 'members'),
      where('active', '==', true)))).size, 2);

    // A second invitation must not downgrade or overwrite an active member.
    await setDoc(doc(admin.db, invitePath(team, memberEmail)), {
      role: 'viewer', active: true, invitedBy: admin.uid, invitedAt: serverTimestamp()
    });
    const downgrade = writeBatch(member.db);
    downgrade.set(doc(member.db, memberPath(team, member.uid)), { name: 'Team member', role: 'viewer',
      active: true, joinedAt: serverTimestamp() });
    downgrade.set(indexDoc(member.db, member.uid, team), { joinedAt: serverTimestamp() });
    downgrade.update(doc(member.db, invitePath(team, memberEmail)), { active: false, acceptedBy: member.uid });
    await assertFails(downgrade.commit());
    assert.equal((await getDoc(doc(member.db, memberPath(team, member.uid)))).data().role, 'member');

    // Revocation removes access; a fresh invitation lets the same account rejoin with a new role.
    await updateDoc(doc(admin.db, memberPath(team, member.uid)), { active: false, revokedAt: serverTimestamp() });
    await assertFails(getDoc(doc(member.db, 'workspaces', team)));
    await setDoc(doc(admin.db, invitePath(team, memberEmail)), {
      role: 'scout', active: true, invitedBy: admin.uid, invitedAt: serverTimestamp()
    });
    const rejoin = writeBatch(member.db);
    rejoin.set(doc(member.db, memberPath(team, member.uid)), { name: 'Team member', role: 'scout',
      active: true, joinedAt: serverTimestamp() });
    rejoin.set(indexDoc(member.db, member.uid, team), { joinedAt: serverTimestamp() });
    rejoin.update(doc(member.db, invitePath(team, memberEmail)), { active: false, acceptedBy: member.uid });
    await rejoin.commit();
    assert.equal((await getDoc(doc(member.db, memberPath(team, member.uid)))).data().role, 'scout');
    assert.equal((await getDoc(doc(member.db, 'workspaces', team))).data().number, 4242);
    await assertFails(getDocs(collection(member.db, 'workspaces', team, 'financeRecords')));
  } finally {
    await Promise.all([deleteApp(admin.app), deleteApp(member.app)]);
  }
});

test('mixed-case verified email claims match a lowercase invitation document', async () => {
  const admin = 'mixed-admin';
  const member = 'mixed-member';
  const { team, db } = await createWorkspace(admin);
  const address = 'mixed.member@example.test';
  const claims = { ...google('Mixed.Member@Example.Test'), name: 'Mixed Member' };
  const memberDb = context(member, claims);
  await setDoc(doc(db, invitePath(team, address)), {
    role: 'member', active: true, invitedBy: admin, invitedAt: serverTimestamp()
  });
  const batch = writeBatch(memberDb);
  batch.set(doc(memberDb, memberPath(team, member)), { name: 'Mixed Member', role: 'member',
    active: true, joinedAt: serverTimestamp() });
  batch.set(indexDoc(memberDb, member, team), { joinedAt: serverTimestamp() });
  batch.update(doc(memberDb, invitePath(team, address)), { active: false, acceptedBy: member });
  await batch.commit();
  assert.equal((await getDoc(doc(memberDb, 'workspaces', team))).data().name, 'Edge Team');
});

test('non-coordinators cannot list legacy finance documents from records', async () => {
  const admin = 'legacy-finance-admin';
  const member = 'legacy-finance-member';
  const { team, db } = await createWorkspace(admin);
  const memberDb = await addMember(team, admin, member, 'member');
  const key = id();
  await environment.withSecurityRulesDisabled(async (ctx) => {
    const legacy = ctx.firestore();
    await setDoc(doc(legacy, recordPath(team, 'purchase', key)), record({
      kind: 'purchase', key, actor: admin, fields: purchaseFields(key, admin)
    }));
  });
  const taskKey = id();
  await setDoc(doc(db, recordPath(team, 'task', taskKey)), record({
    kind: 'task', key: taskKey, actor: admin,
    fields: { id: taskKey, title: 'Visible task', status: 'todo', priority: 'low', tags: [], dateCreated: Date.now() }
  }));
  const nonFinanceKinds = ['task', 'note', 'idea', 'inventory', 'teamEvent', 'matchReport', 'pitReport',
    'scoutAssignment', 'issue', 'checklistTemplate', 'checklistRun', 'matchPlan', 'practiceSession',
    'practiceTrial', 'shortlist', 'scrimmage', 'scrimmageRound', 'bomLine', 'meeting'];
  await assertFails(getDocs(collection(memberDb, 'workspaces', team, 'records')));
  await assertFails(getDoc(doc(memberDb, recordPath(team, 'purchase', key))));
  const visible = await getDocs(query(collection(memberDb, 'workspaces', team, 'records'),
    where('kind', 'in', nonFinanceKinds)));
  assert.equal(visible.size, 1);
  assert.equal(visible.docs[0].data().kind, 'task');
  const all = await getDocs(collection(db, 'workspaces', team, 'records'));
  assert.equal(all.size, 2);
});

test('practice session readiness requires a coordinator to set both fields together', async () => {
  const admin = 'ready-admin';
  const member = 'ready-member';
  const { team, db } = await createWorkspace(admin);
  const memberDb = await addMember(team, admin, member, 'member');
  const session = id();
  const base = { id: session, title: 'Intake repeatability', season: 2026, robotRevision: 'Rev B',
    conditions: 'Three starts from the mark', targetPercent: 80, created: Date.now() };
  const path = recordPath(team, 'practiceSession', session);
  await assertFails(setDoc(doc(memberDb, path), record({ kind: 'practiceSession', key: session,
    actor: member, fields: { ...base, readyAt: Date.now() } })));
  await assertFails(setDoc(doc(memberDb, path), record({ kind: 'practiceSession', key: session,
    actor: member, fields: { ...base, readyBy: member } })));
  await assertFails(setDoc(doc(db, path), record({ kind: 'practiceSession', key: session,
    actor: admin, fields: { ...base, readyAt: Date.now() } })));
  const created = record({ kind: 'practiceSession', key: session, actor: admin, fields: base });
  await setDoc(doc(db, path), created);
  await setDoc(doc(db, path), record({ kind: 'practiceSession', key: session, actor: admin,
    prior: created.revision, fields: { ...base, readyBy: admin, readyAt: Date.now() } }));
  assert.equal((await getDoc(doc(memberDb, path))).data().data.readyBy, admin);
});

test('a signed-off checklist run keeps its contents after completion', async () => {
  const admin = 'checklist-admin';
  const member = 'checklist-member';
  const other = 'checklist-other';
  const { team } = await createWorkspace(admin);
  const memberDb = await addMember(team, admin, member, 'member');
  const otherDb = await addMember(team, admin, other, 'member');
  const key = id();
  const path = recordPath(team, 'checklistRun', key);
  const base = { id: key, templateKey: 'pre-match', title: 'Pre-match',
    items: ['Secure a charged battery', 'Check connectors'], completedIndices: [0, 1], started: Date.now() };
  const created = record({ kind: 'checklistRun', key, actor: member, fields: base });
  await setDoc(doc(memberDb, path), created);
  const completedAt = Date.now();
  const signed = record({ kind: 'checklistRun', key, actor: member, prior: created.revision,
    fields: { ...base, completed: completedAt, completedBy: member } });
  await setDoc(doc(memberDb, path), signed);
  assert.equal((await getDoc(doc(otherDb, path))).data().data.completedBy, member);
  await assertFails(setDoc(doc(otherDb, path), record({ kind: 'checklistRun', key, actor: other,
    prior: signed.revision, fields: { ...base, items: ['Changed item', 'Check connectors'],
      completedIndices: [0, 1], completed: completedAt, completedBy: member } })));
  await assertFails(setDoc(doc(otherDb, path), record({ kind: 'checklistRun', key, actor: other,
    prior: signed.revision, fields: { ...base, completed: completedAt, completedBy: other } })));
  await assertFails(setDoc(doc(otherDb, path), record({ kind: 'checklistRun', key, actor: other,
    prior: signed.revision, fields: base })));
  const second = id();
  const secondBase = { ...base, id: second, completedIndices: [], started: Date.now() };
  const secondPath = recordPath(team, 'checklistRun', second);
  const secondCreated = record({ kind: 'checklistRun', key: second, actor: member, fields: secondBase });
  await setDoc(doc(memberDb, secondPath), secondCreated);
  await assertFails(setDoc(doc(memberDb, secondPath), record({ kind: 'checklistRun', key: second,
    actor: member, prior: secondCreated.revision, fields: { ...secondBase,
      completedIndices: [0, 1], completed: Date.now(), completedBy: admin } })));
});

test('revoking a member invalidates a pre-existing invitation', async () => {
  const admin = 'revoke-invite-admin';
  const member = 'revoke-invite-member';
  const email = emailOf(member);
  const { team, db } = await createWorkspace(admin);
  const memberDb = await addMember(team, admin, member, 'member');
  await setDoc(doc(db, invitePath(team, email)), {
    role: 'viewer', active: true, invitedBy: admin, invitedAt: serverTimestamp()
  });
  await updateDoc(doc(db, memberPath(team, member)), { active: false, revokedAt: serverTimestamp() });
  await assertFails(getDoc(doc(memberDb, 'workspaces', team)));
  const stale = writeBatch(memberDb);
  stale.set(doc(memberDb, memberPath(team, member)), { name: member, role: 'viewer',
    active: true, joinedAt: serverTimestamp() });
  stale.set(indexDoc(memberDb, member, team), { joinedAt: serverTimestamp() });
  stale.update(doc(memberDb, invitePath(team, email)), { active: false, acceptedBy: member });
  await assertFails(stale.commit());
  await setDoc(doc(db, invitePath(team, email)), {
    role: 'scout', active: true, invitedBy: admin, invitedAt: serverTimestamp()
  });
  const fresh = writeBatch(memberDb);
  fresh.set(doc(memberDb, memberPath(team, member)), { name: member, role: 'scout',
    active: true, joinedAt: serverTimestamp() });
  fresh.set(indexDoc(memberDb, member, team), { joinedAt: serverTimestamp() });
  fresh.update(doc(memberDb, invitePath(team, email)), { active: false, acceptedBy: member });
  await fresh.commit();
  assert.equal((await getDoc(doc(memberDb, memberPath(team, member)))).data().role, 'scout');
});

test('a coordinator cannot approve finance under another coordinator name', async () => {
  const admin = 'approve-admin';
  const mentor = 'approve-mentor';
  const { team, db } = await createWorkspace(admin);
  const mentorDb = await seedMember(team, mentor, 'mentor');
  const key = id();
  const base = entryFields(key, admin);
  const submitted = await seedFinance(team, admin, 'financeEntry', key, base);
  await assertFails(setDoc(doc(mentorDb, financePath(team, 'financeEntry', key)),
    record({ kind: 'financeEntry', key, actor: mentor, author: admin, prior: submitted.value.revision,
      fields: { ...base, status: 'approved', approvedBy: admin } })));
  const approved = record({ kind: 'financeEntry', key, actor: mentor, author: admin,
    prior: submitted.value.revision, fields: { ...base, status: 'approved', approvedBy: mentor } });
  await setDoc(doc(mentorDb, financePath(team, 'financeEntry', key)), approved);
  assert.equal((await getDoc(doc(mentorDb, financePath(team, 'financeEntry', key)))).data().data.approvedBy, mentor);
  await assertFails(setDoc(doc(mentorDb, financePath(team, 'financeEntry', key)),
    record({ kind: 'financeEntry', key, actor: mentor, author: admin, prior: approved.revision,
      fields: { ...base, status: 'paid', paidCents: 5000, approvedBy: admin } })));
  await updateDoc(doc(db, memberPath(team, mentor)), { active: false, revokedAt: serverTimestamp() });
  const paid = record({ kind: 'financeEntry', key, actor: admin, author: admin, prior: approved.revision,
    fields: { ...base, status: 'paid', paidCents: 5000, approvedBy: mentor } });
  await setDoc(doc(db, financePath(team, 'financeEntry', key)), paid);
  assert.equal((await getDoc(doc(db, financePath(team, 'financeEntry', key)))).data().data.status, 'paid');
});

test('task writes require the fields the app needs to decode a task', async () => {
  const admin = 'task-schema-admin';
  const member = 'task-schema-member';
  const { team, db } = await createWorkspace(admin);
  const memberDb = await addMember(team, admin, member, 'member');
  const key = id();
  const path = recordPath(team, 'task', key);
  const complete = { id: key, title: 'Check drivetrain', assignedToID: member, status: 'todo',
    priority: 'medium', tags: ['Mechanical'], dateCreated: Date.now() };
  await assertFails(setDoc(doc(memberDb, path), record({ kind: 'task', key, actor: member,
    fields: { id: key, title: 'Check drivetrain', status: 'todo', priority: 'medium' } })));
  await assertFails(setDoc(doc(memberDb, path), record({ kind: 'task', key, actor: member,
    fields: { ...complete, tags: 'Mechanical' } })));
  const { tags: _omittedTags, ...withoutTags } = complete;
  await assertFails(setDoc(doc(memberDb, path), record({ kind: 'task', key, actor: member,
    fields: withoutTags })));
  const { dateCreated: _omittedDate, ...withoutDate } = complete;
  await assertFails(setDoc(doc(memberDb, path), record({ kind: 'task', key, actor: member,
    fields: withoutDate })));
  const created = record({ kind: 'task', key, actor: admin, fields: complete });
  await setDoc(doc(db, path), created);
  await setDoc(doc(memberDb, path), record({ kind: 'task', key, actor: member,
    prior: created.revision, fields: { ...complete, status: 'done' } }));
  assert.equal((await getDoc(doc(db, path))).data().data.status, 'done');
});

test('notebook entries must use the author roster name', async () => {
  const admin = 'note-admin';
  const member = 'note-member';
  const { team, db } = await createWorkspace(admin);
  const memberDb = await addMember(team, admin, member, 'member');
  const key = id();
  const path = recordPath(team, 'note', key);
  const base = { id: key, authorID: member, authorName: admin,
    content: 'Use the outside lane', tags: [], timestamp: Date.now() };
  await assertFails(setDoc(doc(memberDb, path), record({ kind: 'note', key, actor: member, fields: base })));
  const created = record({ kind: 'note', key, actor: member,
    fields: { ...base, authorName: member } });
  await setDoc(doc(memberDb, path), created);
  await assertFails(setDoc(doc(memberDb, path), record({ kind: 'note', key, actor: member,
    prior: created.revision, fields: { ...base, authorName: 'Spoofed name', content: 'Changed decision' } })));
  assert.equal((await getDoc(doc(db, path))).data().data.authorName, member);
});

test('an inactive member without a revocation timestamp cannot accept an invite', async () => {
  const admin = 'legacy-revoke-admin';
  const member = 'legacy-revoke-member';
  const email = emailOf(member);
  const { team, db } = await createWorkspace(admin);
  await environment.withSecurityRulesDisabled(async (ctx) => {
    const raw = ctx.firestore();
    await setDoc(doc(raw, memberPath(team, member)), { name: member, role: 'member',
      active: false, joinedAt: serverTimestamp() });
  });
  await setDoc(doc(db, invitePath(team, email)), {
    role: 'member', active: true, invitedBy: admin, invitedAt: serverTimestamp()
  });
  const memberDb = context(member);
  const batch = writeBatch(memberDb);
  batch.set(doc(memberDb, memberPath(team, member)), { name: member, role: 'member',
    active: true, joinedAt: serverTimestamp() });
  batch.set(indexDoc(memberDb, member, team), { joinedAt: serverTimestamp() });
  batch.update(doc(memberDb, invitePath(team, email)), { active: false, acceptedBy: member });
  await assertFails(batch.commit());
});
