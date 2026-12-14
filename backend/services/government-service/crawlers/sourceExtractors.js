class SourceExtractors {
  sentenceList(text) {
    return text.split(/(?<=\.)\s+(?=[A-Z])/).map(value => value.trim()).filter(Boolean);
  }

  between(text, start, end) {
    const match = text.match(new RegExp(`${start}([\\s\\S]*?)${end}`, 'i'));
    return match?.[1]?.trim() || '';
  }

  drivingRequirements(raw) {
    const content = this.between(raw.bodyText, 'Requirements:?', 'After fulfilling');
    const documents = this.sentenceList(content).filter(value =>
      /^(?:Pass Test page|CNIC of|Medical Form|Fee Slip)/i.test(value));
    return documents.length ? { requiredDocuments: documents } : {};
  }

  policeClearance(raw) {
    const evidence = raw.bodyText.match(/Submit the application along with (CNIC, passport copy & 2 pictures)[^.]*\./i);
    const days = raw.bodyText.match(/within\s+(\d+)\s+working days/i);
    return {
      ...(evidence ? { requiredDocuments: [`Application plus ${evidence[1]} for submission through the relevant SP office.`] } : {}),
      ...(days ? { processingTime: { min: Number(days[1]), max: Number(days[1]), unit: 'working days (official notified target)' } } : {}),
    };
  }

  birthRegistration(raw) {
    const row = raw.tables.flat().find(cells => /Registration\s*&\s*Certificate of Birth/i.test(cells.join(' ')));
    const days = row?.join(' ').match(/\b(\d+)\s+Days?\b/i);
    return days ? { processingTime: { min: Number(days[1]), max: Number(days[1]), unit: 'days (official notified target)' } } : {};
  }

  degreeAttestation(raw) {
    const documents = raw.bodyText.match(/upload clear and legible scanned copies of their ([^.]+)\./i);
    const fee = raw.bodyText.match(/attestation fee is Rs\.\s*([\d,]+)\s+per document/i);
    const patch = {};
    if (documents) patch.requiredDocuments = documents[1].split(/\s+along with\s+|\s*\/\s*/i)
      .map(value => value.trim()).filter(Boolean);
    if (fee) patch.fees = [{
      tier: 'Attestation per selected document', amount: Number(fee[1].replace(/,/g, '')), currency: 'PKR',
    }];
    return patch;
  }
}

const sourceExtractors = new SourceExtractors();
module.exports = {
  SourceExtractors,
  sourceExtractors,
  drivingRequirements: sourceExtractors.drivingRequirements.bind(sourceExtractors),
  policeClearance: sourceExtractors.policeClearance.bind(sourceExtractors),
  birthRegistration: sourceExtractors.birthRegistration.bind(sourceExtractors),
  degreeAttestation: sourceExtractors.degreeAttestation.bind(sourceExtractors),
};
