const { ServiceError, readSession, sendAccessError } = require('./authSession');

function adminOnly(handler) {
  return async (req, res) => {
    res.set('Cache-Control', 'no-store');
    try {
      const account = await readSession(req.get('Authorization'));
      if (account.role !== 'admin') {
        throw new ServiceError(403, 'ADMIN_REQUIRED', 'Admin access is required.');
      }
      res.json({ success: true, ...await handler(req, account) });
    } catch (error) {
      return sendAccessError(res, error);
    }
  };
}

function recordId(id) {
  if (typeof id !== 'string' || !/^[a-f\d]{24}$/i.test(id)) {
    throw new ServiceError(400, 'INVALID_ID', 'Invalid record ID.');
  }
  return id;
}

async function adminPage({ model, filter = {}, fields, populate }, cursor) {
    const query = { ...filter };
    if (cursor !== undefined) query._id = { $lt: recordId(cursor) };
    const pageSize = 25;
    const page = model.find(query).select(fields).sort({ _id: -1 }).limit(pageSize + 1);
    if (populate) page.populate(...populate);
    const rows = await page.lean();
    const data = rows.slice(0, pageSize).map(({ _id, ...item }) => ({
      id: String(_id), ...item,
    }));
    return { data, nextCursor: rows.length > pageSize ? data.at(-1).id : null };
}

function registerModeration(router, path, { model, filter, listFilter, fields, update, populate }) {
  router.get(path, adminOnly(req => adminPage({
    model, filter: listFilter ? { ...filter, ...listFilter(req.query) } : filter, fields, populate,
  }, req.query.cursor)));
  router.delete(path + '/:recordId', adminOnly(async (req, account) => {
    const id = recordId(req.params.recordId);
    const removed = await model.findOneAndUpdate(
      { ...filter, _id: id },
      update(account.id, new Date()),
      { returnDocument: 'after', projection: { _id: 1 } },
    );
    if (!removed) {
      throw new ServiceError(404, 'RECORD_UNAVAILABLE', 'The record is unavailable or already removed.');
    }
    return { data: { id } };
  }));
}

module.exports = { registerModeration, adminOnly, adminPage, recordId };
