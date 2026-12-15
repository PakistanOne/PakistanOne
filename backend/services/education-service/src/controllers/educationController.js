const mongoose = require('mongoose');
const Institute = require('../models/Institute');
const {
  updateComsatsAdmissionData
} = require('../services/comsatsscrapper/comsatsUpdater');

class EducationController {
  Institute = Institute;
  updateComsatsAdmissionData = updateComsatsAdmissionData;

  // Escape special characters used in search text.
  escapeSearchRegex(value) {
    return String(value).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  }

  // GET ALL INSTITUTES, SEARCH AND CATEGORY FILTER
  // GET /api/institutes
  async getInstitutesByCategory(req, res) {
    try {
      const { category, search } = req.query;

      const filter = {};

      if (category && String(category).trim()) {
        filter.category = String(category).trim().toLowerCase();
      }

      if (search && String(search).trim()) {
        const safeSearch = this.escapeSearchRegex(
          String(search).trim()
        );

        const searchRegex = new RegExp(safeSearch, 'i');

        filter.$or = [
          { name: searchRegex },
          { address: searchRegex },
          { city: searchRegex },
          { 'programs.name': searchRegex },
          { 'programs.field': searchRegex }
        ];
      }

      const institutes = await this.Institute.find(filter);

      return res.status(200).json(institutes);
    } catch (error) {
      console.error('Get institutes error:', error);

      return res.status(500).json({
        message: 'Unable to retrieve institutes.',
        error: error.message
      });
    }
  }

  // Convert degrees to radians for distance calculation.
  toRadians(degrees) {
    return degrees * (Math.PI / 180);
  }

  // Calculate distance between two coordinates using Haversine.
  calculateDistanceKm(latitude1, longitude1, latitude2, longitude2) {
    const earthRadiusKm = 6371;

    const latitudeDifference = this.toRadians(
      latitude2 - latitude1
    );

    const longitudeDifference = this.toRadians(
      longitude2 - longitude1
    );

    const firstLatitude = this.toRadians(latitude1);
    const secondLatitude = this.toRadians(latitude2);

    const haversineValue =
      Math.sin(latitudeDifference / 2) ** 2 +
      Math.cos(firstLatitude) *
        Math.cos(secondLatitude) *
        Math.sin(longitudeDifference / 2) ** 2;

    const angularDistance =
      2 *
      Math.atan2(
        Math.sqrt(haversineValue),
        Math.sqrt(1 - haversineValue)
      );

    return earthRadiusKm * angularDistance;
  }

  // GET NEARBY INSTITUTES
  // GET /api/institutes/nearby
  async getNearbyInstitutes(req, res) {
    try {
      const {
        latitude,
        longitude,
        radius = 20,
        category
      } = req.query;

      const userLatitude = Number(latitude);
      const userLongitude = Number(longitude);
      const radiusKm = Number(radius);

      if (
        !Number.isFinite(userLatitude) ||
        userLatitude < -90 ||
        userLatitude > 90
      ) {
        return res.status(400).json({
          message:
            'Latitude must be a valid number between -90 and 90.'
        });
      }

      if (
        !Number.isFinite(userLongitude) ||
        userLongitude < -180 ||
        userLongitude > 180
      ) {
        return res.status(400).json({
          message:
            'Longitude must be a valid number between -180 and 180.'
        });
      }

      if (
        !Number.isFinite(radiusKm) ||
        radiusKm <= 0
      ) {
        return res.status(400).json({
          message: 'Radius must be greater than zero.'
        });
      }

      const filter = {};

      if (category && String(category).trim()) {
        filter.category = String(category)
          .trim()
          .toLowerCase();
      }

      const institutes = await this.Institute.find(filter).lean();

      const nearbyInstitutes = institutes
        .filter((institute) => {
          return (
            Number.isFinite(Number(institute.latitude)) &&
            Number.isFinite(Number(institute.longitude))
          );
        })
        .map((institute) => {
          const distanceKm = this.calculateDistanceKm(
            userLatitude,
            userLongitude,
            Number(institute.latitude),
            Number(institute.longitude)
          );

          return {
            ...institute,
            distanceKm:
              Math.round(distanceKm * 100) / 100
          };
        })
        .filter((institute) => {
          return institute.distanceKm <= radiusKm;
        })
        .sort((first, second) => {
          return first.distanceKm - second.distanceKm;
        });

      return res.status(200).json({
        count: nearbyInstitutes.length,
        radiusKm,
        institutes: nearbyInstitutes
      });
    } catch (error) {
      console.error('Nearby institutes error:', error);

      return res.status(500).json({
        message: 'Unable to retrieve nearby institutes.',
        error: error.message
      });
    }
  }

  // GET ONE INSTITUTE BY ID
  // GET /api/institutes/:id
  async getInstituteById(req, res) {
    try {
      const { id } = req.params;

      if (!mongoose.Types.ObjectId.isValid(id)) {
        return res.status(400).json({
          message: 'Invalid institute ID.'
        });
      }

      const institute = await this.Institute.findById(id);

      if (!institute) {
        return res.status(404).json({
          message: 'Institute not found.'
        });
      }

      return res.status(200).json(institute);
    } catch (error) {
      console.error('Get institute details error:', error);

      return res.status(500).json({
        message: 'Unable to retrieve institute details.',
        error: error.message
      });
    }
  }

  // BEST OPTION FEATURE
  // POST /api/institutes/best-option
  // Convert a value to a valid number.
  // When it is missing or invalid, use the fallback value.
  getSafeNumber(value, fallback = 0) {
    const convertedValue = Number(value);

    return Number.isFinite(convertedValue)
      ? convertedValue
      : fallback;
  }

  // Round percentages and scores to two decimal places.
  roundToTwo(value) {
    return Math.round((value + Number.EPSILON) * 100) / 100;
  }

  // Convert text to lowercase so program matching is easier.
  normalizeText(value) {
    return String(value || '')
      .trim()
      .toLowerCase();
  }

  // Protect MongoDB regular expressions from special characters.
  escapeRegex(value) {
    return String(value).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  }

  // Check whether the desired program matches the program name or field.
  normalizeProgramName(value) {
    return this.normalizeText(value)
      .replace(
        /\b(bachelor of science|bachelor|b\.sc\.?|bsc|bs|bcs)\b/g,
        ' '
      )
      .replace(/[^a-z0-9]+/g, ' ')
      .replace(/\s+/g, ' ')
      .trim();
  }

  isProgramMatch(program, desiredProgram) {
    const desired = this.normalizeProgramName(desiredProgram);
    const programName = this.normalizeProgramName(program.name);
    const programField = this.normalizeProgramName(program.field);

    if (!desired) {
      return false;
    }

    return (
      programName === desired ||
      programField === desired
    );
  }

  // Get the closing merit stored in previousClosingMerits.
  getEstimatedClosingMerit(program) {
    if (
      !Array.isArray(program.previousClosingMerits) ||
      program.previousClosingMerits.length === 0
    ) {
      return null;
    }

    const meritRecord = program.previousClosingMerits.find((record) => {
      return Number.isFinite(Number(record.meritValue));
    });

    if (!meritRecord) {
      return null;
    }

    return Number(meritRecord.meritValue);
  }

  // Calculate merit according to the formula stored for each program.
  calculateProgramAggregate({
    program,
    matricPercentage,
    intermediatePercentage,
    entryTestPercentage
  }) {
    const meritFormula = program.meritFormula || {};

    const matricWeight = this.getSafeNumber(
      meritFormula.matricWeight,
      0
    );

    const intermediateWeight = this.getSafeNumber(
      meritFormula.intermediateWeight,
      0
    );

    const entryTestWeight = this.getSafeNumber(
      meritFormula.entryTestWeight,
      0
    );

    const totalWeight =
      matricWeight +
      intermediateWeight +
      entryTestWeight;

    /*
      Some old university records may not have a merit formula.

      In that case, Intermediate percentage is temporarily used
      as the calculated aggregate so the API does not crash.
    */
    if (totalWeight <= 0) {
      return this.roundToTwo(intermediatePercentage);
    }

    const calculatedAggregate =
      (
        matricPercentage * matricWeight +
        intermediatePercentage * intermediateWeight +
        entryTestPercentage * entryTestWeight
      ) / totalWeight;

    return this.roundToTwo(calculatedAggregate);
  }

  // Find scholarships that may apply to the student's program.
  getMatchingScholarships({
    scholarships,
    programName,
    calculatedAggregate,
    intermediatePercentage
  }) {
    if (!Array.isArray(scholarships)) {
      return [];
    }

    return scholarships
      .filter((scholarship) => {
        if (scholarship.isAvailable === false) {
          return false;
        }

        const applicablePrograms = Array.isArray(
          scholarship.applicablePrograms
        )
          ? scholarship.applicablePrograms
          : [];

        const programRestrictionMatches =
          applicablePrograms.length === 0 ||
          applicablePrograms.some((name) => {
            return (
              this.normalizeProgramName(name) ===
              this.normalizeProgramName(programName)
            );
          });

        if (!programRestrictionMatches) {
          return false;
        }

        const scholarshipType = this.normalizeText(
          scholarship.type
        );

        /*
          Need-based scholarships are shown as possible support.
          Final eligibility will be checked by the university.
        */
        if (scholarshipType === 'need-based') {
          return true;
        }

        /*
          A merit scholarship must have a real numerical
          requirement in the database before we automatically
          recommend it.
        */
        if (scholarshipType === 'merit') {
          const minimumAggregate = Number(
            scholarship.minAggregatePercentage
          );

          const minimumIntermediate = Number(
            scholarship.minIntermediatePercentage
          );

          const hasAggregateRequirement =
            Number.isFinite(minimumAggregate) &&
            minimumAggregate > 0;

          if (!hasAggregateRequirement) {
            return false;
          }

          const meetsAggregate =
            calculatedAggregate >= minimumAggregate;

          const meetsIntermediate =
            !Number.isFinite(minimumIntermediate) ||
            minimumIntermediate <= 0 ||
            intermediatePercentage >= minimumIntermediate;

          return meetsAggregate && meetsIntermediate;
        }

        return false;
      })
      .map((scholarship) => {
        return {
          name: scholarship.name,
          type: scholarship.type,
          description: scholarship.description,
          discountType: scholarship.discountType,
          discountValue: this.getSafeNumber(
            scholarship.discountValue,
            0
          ),
          applicationLink: scholarship.applicationLink
        };
      });
  }

  // Return scholarship information stored by the institute for proof popup.
  getAllAvailableScholarships(scholarships) {
    if (!Array.isArray(scholarships)) {
      return [];
    }

    return scholarships
      .filter((scholarship) => scholarship.isAvailable !== false)
      .map((scholarship) => {
        return {
          name: scholarship.name || '',
          type: scholarship.type || '',
          description: scholarship.description || '',
          eligibilityCriteria: Array.isArray(
            scholarship.eligibilityCriteria
          )
            ? scholarship.eligibilityCriteria
            : [],
          awardType: scholarship.awardType || '',
          awardValue: this.getSafeNumber(
            scholarship.awardValue,
            0
          ),
          discountType: scholarship.discountType || '',
          discountValue: this.getSafeNumber(
            scholarship.discountValue,
            0
          ),
          coverageDetails: scholarship.coverageDetails || '',
          applicationLink: scholarship.applicationLink || ''
        };
      });
  }

  formatDateOnly(value) {
    if (!value) {
      return null;
    }

    const date = new Date(value);

    if (Number.isNaN(date.getTime())) {
      return String(value);
    }

    return date.toISOString().slice(0, 10);
  }

  // Create structured proof so the frontend can show statistics in a popup.
  buildSelectionProof({
    university,
    program,
    input,
    minimumMatric,
    minimumIntermediate,
    minimumEntryTest,
    meetsMatricRequirement,
    meetsIntermediateRequirement,
    meetsEntryTestRequirement,
    calculatedAggregate,
    closingMerit,
    meritDifference,
    semesterFee,
    semesterBudget,
    budgetDifference,
    withinBudget,
    admissionStatus,
    cityMatched,
    recommendationLevel,
    matchScore,
    matchingScholarships,
    availableScholarships
  }) {
    const meritFormula = program.meritFormula || {};

    return {
      title: 'Why this university was selected',
      source: 'Based on institute data available in PakistanOne.',
      programMatch: {
        desiredProgram: input.desiredProgram,
        matchedProgram: program.name || '',
        matchedField: program.field || program.name || '',
        universityName: university.name || '',
        city: university.city || '',
        cityMatched
      },
      eligibility: {
        matric: {
          entered: input.matricPercentage,
          required: minimumMatric,
          passed: meetsMatricRequirement
        },
        intermediate: {
          entered: input.intermediatePercentage,
          required: minimumIntermediate,
          passed: meetsIntermediateRequirement
        },
        entryTest: {
          entered: input.entryTestPercentage,
          required: minimumEntryTest,
          requiredByProgram: program.entryTestRequired === true,
          passed: meetsEntryTestRequirement
        },
        resultAwaiting: {
          selectedByUser: Boolean(input.resultAwaiting),
          allowedByProgram: program.resultAwaitingAllowed === true,
          rule: program.resultAwaitingRule || ''
        }
      },
      merit: {
        matricWeight: this.getSafeNumber(
          meritFormula.matricWeight,
          0
        ),
        intermediateWeight: this.getSafeNumber(
          meritFormula.intermediateWeight,
          0
        ),
        entryTestWeight: this.getSafeNumber(
          meritFormula.entryTestWeight,
          0
        ),
        calculatedAggregate,
        closingMerit,
        meritDifference
      },
      budget: {
        enteredSemesterBudget: semesterBudget,
        semesterFee,
        difference: budgetDifference,
        withinBudget
      },
      admission: {
        status: admissionStatus,
        admissionOpenDate: this.formatDateOnly(
          program.admissionOpenDate ||
            university.admissionOpenDate
        ),
        lastDateToApply: this.formatDateOnly(
          program.lastDateToApplyDate ||
            university.lastDateToApplyDate ||
            university.lastDateToApply
        ),
        entryTestDate: this.formatDateOnly(
          program.entryTestDate ||
            university.entryTestDate
        ),
        applicationPortalUrl:
          program.applicationLink ||
          university.applicationPortalUrl ||
          university.website ||
          ''
      },
      ranking: {
        recommendationLevel,
        matchScore
      },
      scholarships: {
        matchedCount: matchingScholarships.length,
        availableCount: availableScholarships.length,
        matched: matchingScholarships,
        available: availableScholarships
      }
    };
  }

  // Create a score out of 100 for ranking universities.
  calculateMatchScore({
    calculatedAggregate,
    closingMerit,
    withinBudget,
    fee,
    budget,
    admissionStatus,
    cityMatched
  }) {
    let score = 45;

    // Merit contributes up to 30 points.
    if (closingMerit !== null) {
      const meritDifference =
        calculatedAggregate - closingMerit;

      if (meritDifference >= 5) {
        score += 30;
      } else if (meritDifference >= 0) {
        score += 25;
      } else if (meritDifference >= -3) {
        score += 15;
      } else {
        score += 5;
      }
    } else {
      // No closing-merit data is available.
      score += 15;
    }

    // Budget contributes up to 15 points.
    if (fee <= 0) {
      score += 5;
    } else if (withinBudget) {
      score += 15;
    } else if (fee <= budget * 1.15) {
      score += 7;
    }

    // Admission status contributes up to 5 points.
    if (admissionStatus === 'open') {
      score += 5;
    } else if (admissionStatus === 'unknown') {
      score += 2;
    }

    // Preferred city contributes 5 points.
    if (cityMatched) {
      score += 5;
    }

    return Math.min(Math.round(score), 100);
  }

  // Decide what recommendation label should be displayed.
  getRecommendationLevel({
    admissionStatus,
    calculatedAggregate,
    closingMerit,
    withinBudget
  }) {
    if (admissionStatus === 'closed') {
      return 'Admissions Closed';
    }

    if (closingMerit === null) {
      return withinBudget
        ? 'Good Option'
        : 'Possible Option';
    }

    const meritDifference =
      calculatedAggregate - closingMerit;

    if (meritDifference >= 5 && withinBudget) {
      return 'Strong Option';
    }

    if (meritDifference >= 0 && withinBudget) {
      return 'Good Option';
    }

    if (meritDifference >= -3) {
      return 'Ambitious Option';
    }

    return 'Low Chance Option';
  }

  // Main Best Option controller.
  async getBestOptions(req, res) {
    try {
      const {
        matricPercentage,
        intermediatePercentage,
        entryTestPercentage = 0,
        desiredProgram,
        fieldOfInterest,
        budget,
        city,
        resultAwaiting = false
      } = req.body;

      /*
        Flutter may send either desiredProgram or fieldOfInterest.
        Supporting both names makes the API easier to connect later.
      */
      const selectedProgram =
        desiredProgram || fieldOfInterest;

      const matric = Number(matricPercentage);
      const intermediate = Number(intermediatePercentage);
      const entryTest = Number(entryTestPercentage);
      const semesterBudget = Number(budget);

      // Validate required fields.
      if (!selectedProgram || !String(selectedProgram).trim()) {
        return res.status(400).json({
          message: 'Desired program or field of interest is required.'
        });
      }

      if (
        !Number.isFinite(matric) ||
        matric < 0 ||
        matric > 100
      ) {
        return res.status(400).json({
          message: 'Matric percentage must be between 0 and 100.'
        });
      }

      if (
        !Number.isFinite(intermediate) ||
        intermediate < 0 ||
        intermediate > 100
      ) {
        return res.status(400).json({
          message:
            'Intermediate or first-year percentage must be between 0 and 100.'
        });
      }

      if (
        !Number.isFinite(entryTest) ||
        entryTest < 0 ||
        entryTest > 100
      ) {
        return res.status(400).json({
          message:
            'Entry-test percentage must be between 0 and 100.'
        });
      }

      if (
        !Number.isFinite(semesterBudget) ||
        semesterBudget < 0
      ) {
        return res.status(400).json({
          message:
            'Semester budget must be a valid positive number.'
        });
      }

      // Only search university documents.
      const universityFilter = {
        category: 'university'
      };

      // Apply preferred-city filtering when the user enters a city.
      if (city && String(city).trim()) {
        universityFilter.city = {
          $regex: this.escapeRegex(String(city).trim()),
          $options: 'i'
        };
      }

      const universities = await this.Institute.find(
        universityFilter
      ).lean();

      const recommendations = [];
      let matchingProgramCount = 0;
      let ineligibleProgramCount = 0;

      for (const university of universities) {
        const programs = Array.isArray(university.programs)
          ? university.programs
          : [];

        for (const program of programs) {
          if (!this.isProgramMatch(program, selectedProgram)) {
            continue;
          }

          matchingProgramCount += 1;

          // Ignore programs explicitly marked as unavailable.
          if (program.isCurrentlyOffered === false) {
            continue;
          }

          const minimumIntermediate =
            this.getSafeNumber(
              program.minIntermediatePercentage,
              this.getSafeNumber(program.minMarksRequired, 0)
            );

          const minimumMatric =
            this.getSafeNumber(
              program.minMatricPercentage,
              0
            );

          const minimumEntryTest =
            this.getSafeNumber(
              program.minEntryTestPercentage,
              0
            );

          const entryTestRequired =
            program.entryTestRequired === true;

          const meetsIntermediateRequirement =
            intermediate >= minimumIntermediate;

          const meetsMatricRequirement =
            minimumMatric <= 0 ||
            matric >= minimumMatric;

          const meetsEntryTestRequirement =
            !entryTestRequired ||
            minimumEntryTest <= 0 ||
            entryTest >= minimumEntryTest;

          const isEligible =
            meetsIntermediateRequirement &&
            meetsMatricRequirement &&
            meetsEntryTestRequirement;

          /*
            Best Option should show universities where the student
            can actually apply, so ineligible programs are not added
            to the recommendation list.
          */
          if (!isEligible) {
            ineligibleProgramCount += 1;
            continue;
          }

          const calculatedAggregate =
            this.calculateProgramAggregate({
              program,
              matricPercentage: matric,
              intermediatePercentage: intermediate,
              entryTestPercentage: entryTest
            });

          const estimatedClosingMerit =
            this.getEstimatedClosingMerit(program);

          const semesterFee =
            this.getSafeNumber(program.fee, 0);

          const withinBudget =
            semesterFee <= 0 ||
            semesterFee <= semesterBudget;

          const admissionStatus =
            program.admissionStatus &&
            program.admissionStatus !== 'unknown'
              ? this.normalizeText(program.admissionStatus)
              : this.normalizeText(
                  university.admissionStatus || 'unknown'
                );

          const cityMatched =
            !city ||
            this.normalizeText(university.city) ===
              this.normalizeText(city);

          const scholarships =
            this.getMatchingScholarships({
              scholarships: university.scholarships,
              programName: program.name,
              calculatedAggregate,
              intermediatePercentage: intermediate
            });

          const availableScholarships =
            this.getAllAvailableScholarships(
              university.scholarships
            );

          const meritDifference =
            estimatedClosingMerit === null
              ? null
              : this.roundToTwo(
                  calculatedAggregate -
                    estimatedClosingMerit
                );

          const budgetDifference =
            semesterFee <= 0
              ? null
              : Math.round(
                  semesterBudget - semesterFee
                );

          const recommendationLevel =
            this.getRecommendationLevel({
              admissionStatus,
              calculatedAggregate,
              closingMerit: estimatedClosingMerit,
              withinBudget
            });

          const matchScore =
            this.calculateMatchScore({
              calculatedAggregate,
              closingMerit: estimatedClosingMerit,
              withinBudget,
              fee: semesterFee,
              budget: semesterBudget,
              admissionStatus,
              cityMatched
            });

          const reasons = [];

          reasons.push(
            `You meet the minimum Intermediate requirement of ${minimumIntermediate}%.`
          );

          if (resultAwaiting) {
            reasons.push(
              'Your first-year marks were used because you selected result awaiting.'
            );
          }

          if (estimatedClosingMerit !== null) {
            if (meritDifference >= 0) {
              reasons.push(
                `Your calculated aggregate is ${meritDifference}% above the closing merit.`
              );
            } else {
              reasons.push(
                `Your calculated aggregate is ${Math.abs(
                  meritDifference
                )}% below the closing merit.`
              );
            }
          } else {
            reasons.push(
              'Closing merit data is not available, so this recommendation is based on eligibility, budget and admission data.'
            );
          }

          if (semesterFee <= 0) {
            reasons.push(
              'The semester fee is not currently available.'
            );
          } else if (withinBudget) {
            reasons.push(
              `The semester fee of PKR ${semesterFee.toLocaleString(
                'en-PK'
              )} is within your budget.`
            );
          } else {
            reasons.push(
              `The semester fee of PKR ${semesterFee.toLocaleString(
                'en-PK'
              )} is above your budget.`
            );
          }

          if (cityMatched && city) {
            reasons.push(
              `The university matches your preferred city: ${university.city}.`
            );
          }

          if (admissionStatus === 'open') {
            reasons.push(
              'Admissions are currently marked as open.'
            );
          } else if (admissionStatus === 'closed') {
            reasons.push(
              'Admissions are currently marked as closed.'
            );
          } else {
            reasons.push(
              'The current admission status is not confirmed.'
            );
          }

          const selectionProof =
            this.buildSelectionProof({
              university,
              program,
              input: {
                matricPercentage: matric,
                intermediatePercentage: intermediate,
                entryTestPercentage: entryTest,
                desiredProgram: selectedProgram,
                resultAwaiting
              },
              minimumMatric,
              minimumIntermediate,
              minimumEntryTest,
              meetsMatricRequirement,
              meetsIntermediateRequirement,
              meetsEntryTestRequirement,
              calculatedAggregate,
              closingMerit: estimatedClosingMerit,
              meritDifference,
              semesterFee,
              semesterBudget,
              budgetDifference,
              withinBudget,
              admissionStatus,
              cityMatched,
              recommendationLevel,
              matchScore,
              matchingScholarships: scholarships,
              availableScholarships
            });

          recommendations.push({
            universityId: university._id,
            universityName: university.name,
            universityCity: university.city,
            universityAddress: university.address,
            contact: university.contact,
            website: university.website,
            imageUrl: university.imageUrl || '',

            programName: program.name,
            field: program.field || program.name,

            minimumIntermediatePercentage:
              minimumIntermediate,

            entryTestRequired,

            calculatedAggregate,
            estimatedClosingMerit,
            closingMerit: estimatedClosingMerit,
            meritDifference,

            minimumMatricPercentage: minimumMatric,
            minimumEntryTestPercentage: minimumEntryTest,
            meetsMatricRequirement,
            meetsIntermediateRequirement,
            meetsEntryTestRequirement,
            resultAwaitingAllowed:
              program.resultAwaitingAllowed === true,
            resultAwaitingRule:
              program.resultAwaitingRule || '',
            meritFormula: program.meritFormula || {},

            semesterFee,
            enteredSemesterBudget: semesterBudget,
            budgetDifference,
            withinBudget,

            admissionStatus,
            lastDateToApply:
              program.lastDateToApplyDate ||
              university.lastDateToApplyDate ||
              university.lastDateToApply ||
              null,

            recommendationLevel,
            matchScore,
            reasons,
            scholarships,
            availableScholarships,
            selectionProof
          });
        }
      }

      // Highest recommendation score appears first.
      recommendations.sort((first, second) => {
        return second.matchScore - first.matchScore;
      });

      return res.status(200).json({
        input: {
          matricPercentage: matric,
          intermediatePercentage: intermediate,
          entryTestPercentage: entryTest,
          desiredProgram: selectedProgram,
          semesterBudget,
          preferredCity: city || 'Any city',
          resultAwaiting: Boolean(resultAwaiting)
        },
        totalUniversitiesChecked: universities.length,
        matchingProgramCount,
        ineligibleProgramCount,
        recommendationCount: recommendations.length,
        recommendations
      });
    } catch (error) {
      console.error('Best Option error:', error);

      return res.status(500).json({
        message:
          'An error occurred while calculating the best university options.',
        error: error.message
      });
    }
  }

  async refreshComsatsAdmissionData(req, res) {
    try {
      const result =
        await this.updateComsatsAdmissionData();

      return res.status(200).json({
    message:
      'COMSATS admission data updated successfully.',

    scrapedData: result.scrapedData,

    savedData: {
      id: result.updatedInstitute._id,
      name: result.updatedInstitute.name,
      admissionStatus:
        result.updatedInstitute.admissionStatus,
      admissionOpenDate:
        result.updatedInstitute.admissionOpenDate,
      lastDateToApplyDate:
        result.updatedInstitute.lastDateToApplyDate,
      entryTestDate:
        result.updatedInstitute.entryTestDate,
      updatedAt:
        result.updatedInstitute.updatedAt
    }
  });
    } catch (error) {
      console.error(
        'COMSATS update error:',
        error.message
      );

      return res.status(500).json({
        message:
          'Unable to update COMSATS admission data.',
        error: error.message
      });
    }
  }
}

const instance = new EducationController();

module.exports = {
  getInstitutesByCategory: instance.getInstitutesByCategory.bind(instance),
  getNearbyInstitutes: instance.getNearbyInstitutes.bind(instance),
  getInstituteById: instance.getInstituteById.bind(instance),
  getBestOptions: instance.getBestOptions.bind(instance),
  refreshComsatsAdmissionData: instance.refreshComsatsAdmissionData.bind(instance),
};
