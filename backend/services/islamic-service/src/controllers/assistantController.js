const AzkarRepository = require('../repositories/AzkarRepository');
const AsmaUlHusnaRepository = require('../repositories/AsmaUlHusnaRepository');
const MosqueRepository = require('../repositories/MosqueRepository');
const Mosque = require('../models/Mosque');
const AsmaUlHusna = require('../models/AsmaUlHusna');
const Azkar = require('../models/Azkar');
const { buildTimingUpdate, findDisplayedTiming, pakistanDateKey } = require('../services/jamaatTimingService');
const { createAssistant } = require('../../../../shared/geminiAssistant');

class IslamicAssistantController {
  constructor({
    Mosque: providedMosque = new MosqueRepository(Mosque),
    AsmaUlHusna: providedAsmaUlHusna = new AsmaUlHusnaRepository(AsmaUlHusna),
    Azkar: providedAzkar = new AzkarRepository(Azkar),
    buildTimingUpdate: providedBuildTimingUpdate = buildTimingUpdate,
    findDisplayedTiming: providedFindDisplayedTiming = findDisplayedTiming,
    pakistanDateKey: providedPakistanDateKey = pakistanDateKey,
    createAssistant: providedCreateAssistant = createAssistant,
  } = {}) {
    this.Mosque = providedMosque;
    this.AsmaUlHusna = providedAsmaUlHusna;
    this.Azkar = providedAzkar;
    this.buildTimingUpdate = providedBuildTimingUpdate;
    this.findDisplayedTiming = providedFindDisplayedTiming;
    this.pakistanDateKey = providedPakistanDateKey;
    this.createAssistant = providedCreateAssistant;
    this.handler = this.createAssistant({ instruction: 'You are the PakistanOne Islamic Services Assistant. Use provided records for mosque addresses, schedules and app content. Only report recorded times for their stated Pakistan date. Never estimate a missing Jamaat or prayer time, infer a nearby mosque without a location, invent scripture or references, or present a religious ruling as authoritative. You can give clearly labelled general Islamic information when appropriate.', retrieve: this.retrieve.bind(this) });
  }

  async retrieve(question, terms) {
      const match = { $regex: terms.join('|'), $options: 'i' };
      const fields = (names) => ({ $or: names.map(field => ({ [field]: match })) });
      const suppliedDate = question.match(/\b\d{4}-\d{2}-\d{2}\b/)?.[0];
      const parsedDate = suppliedDate && new Date(suppliedDate + 'T00:00:00Z');
      const date = !suppliedDate ? this.pakistanDateKey() :
        Number.isFinite(+parsedDate) && parsedDate.toISOString().slice(0, 10) === suppliedDate ? suppliedDate : null;
      const [mosques, names, azkar] = await Promise.all([
        terms.length ? this.Mosque.find({ isActive: true, ...fields(['name', 'address']) }, 'name address')
          .limit(4).maxTimeMS(5000).lean() : [],
        terms.length ? this.AsmaUlHusna.find(fields(['arabic', 'transliteration', 'meaningEnglish', 'meaningUrdu']),
          'number arabic transliteration meaningEnglish meaningUrdu -_id').limit(6).maxTimeMS(5000).lean() : [],
        terms.length ? this.Azkar.find(fields(['category', 'title', 'arabic', 'translationEnglish']),
          'category title arabic transliteration translationEnglish reference repeatCount -_id').limit(6).maxTimeMS(5000).lean() : [],
      ]);
      const mosqueRecords = await Promise.all(mosques.map(async ({ _id, name, address }) => {
        const { timing } = date ? await this.findDisplayedTiming(_id, date) : {};
        return { name, address, date, jamaat: timing ? this.buildTimingUpdate(timing) : null };
      }));
      return { mosques: mosqueRecords, names, azkar };
    }

  ask(req, res) {
    return this.handler(req, res);
  }
}

const instance = new IslamicAssistantController();
module.exports = instance.ask.bind(instance);
module.exports.IslamicAssistantController = IslamicAssistantController;
module.exports.instance = instance;
