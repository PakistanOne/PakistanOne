const Announcement = require('../models/Announcement');
const { createAssistant } = require('../../../../shared/geminiAssistant');

class AssistantController {
  Announcement = Announcement;
  instruction = 'You are the PakistanOne Alerts and Safety Assistant. For app announcements use only the provided records and identify them as community reports with their publication date. Never infer current conditions, claim an alert is verified, or claim help was dispatched. You cannot send alerts or SOS. Provide general safety information only when relevant. Do not provide private contact details or instructions for causing harm. For an immediate emergency tell the user to contact local emergency services directly.';

  async retrieve(_question, terms) {
      const publicFilter = { status: 'published', publishedAt: { $type: 'date' }, audience: 'everyone' };
      const filter = terms.length ? {
        ...publicFilter,
        $or: ['title', 'description', 'category'].map(field => ({
          [field]: { $regex: terms.join('|'), $options: 'i' },
        })),
      } : publicFilter;
      return this.Announcement.find(filter, 'title description category publishedAt -_id')
        .sort({ publishedAt: -1 }).limit(8).maxTimeMS(5000).lean();
    }

  createHandler() {
    return createAssistant({ instruction: this.instruction, retrieve: this.retrieve.bind(this) });
  }
}

const instance = new AssistantController();

module.exports = instance.createHandler();
