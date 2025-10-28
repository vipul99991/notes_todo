import 'package:flutter/material.dart';
import '../models/note.dart';

class TemplateData {
  static List<NoteTemplate> get defaultTemplates => [
        // Daily Planning Templates
        NoteTemplate(
          name: 'Daily Planner',
          description: 'Plan your day with tasks and priorities',
          emoji: '📅',
          color: const Color(0xFF6C5CE7),
          content:
              '''# Today's Plan - ${DateTime.now().toString().split(' ')[0]}

## 🎯 Top Priorities
- [ ] 
- [ ] 
- [ ] 

## 📋 Tasks
- [ ] 
- [ ] 
- [ ] 
- [ ] 

## 💡 Ideas & Notes
- 
- 

## 🌟 Goals for Today
- 
- 

## 📈 Progress Review
- What went well: 
- What to improve: 
- Tomorrow's focus: ''',
          type: NoteType.checklist,
          tags: ['planning', 'daily', 'productivity'],
        ),

        NoteTemplate(
          name: 'Weekly Review',
          description: 'Reflect on your week and plan ahead',
          emoji: '📊',
          color: const Color(0xFF00B894),
          content:
              '''# Weekly Review - Week of ${DateTime.now().toString().split(' ')[0]}

## 🏆 Wins This Week
- 
- 
- 

## 📚 Lessons Learned
- 
- 
- 

## 🎯 Goals for Next Week
- [ ] 
- [ ] 
- [ ] 

## 📈 Metrics & Progress
- Health: 
- Work: 
- Personal: 
- Learning: 

## 🔄 Habits to Continue
- 
- 

## ⚡ Habits to Change
- 
- ''',
          type: NoteType.text,
          tags: ['review', 'weekly', 'reflection'],
        ),

        // Meeting Templates
        NoteTemplate(
          name: 'Meeting Notes',
          description: 'Structured template for meeting notes',
          emoji: '🤝',
          color: const Color(0xFF74B9FF),
          content: '''# Meeting Notes

**Date:** ${DateTime.now().toString().split(' ')[0]}
**Time:** 
**Attendees:** 
**Meeting Type:** 

## 📋 Agenda
1. 
2. 
3. 

## 💬 Discussion Points
- 
- 
- 

## ✅ Action Items
- [ ] **[Name]** - 
- [ ] **[Name]** - 
- [ ] **[Name]** - 

## 🔑 Key Decisions
- 
- 

## 📅 Next Steps
- Next meeting: 
- Follow-up date: 

## 📝 Additional Notes
''',
          type: NoteType.text,
          tags: ['meeting', 'work', 'notes'],
        ),

        // Project Templates
        NoteTemplate(
          name: 'Project Planning',
          description: 'Comprehensive project planning template',
          emoji: '🚀',
          color: const Color(0xFFE17055),
          content: '''# Project: [Project Name]

## 🎯 Project Overview
**Start Date:** 
**End Date:** 
**Status:** Planning

## 📝 Description
Brief description of the project...

## 🎯 Goals & Objectives
- 
- 
- 

## 📊 Success Metrics
- 
- 
- 

## 👥 Team Members
- **Project Manager:** 
- **Team Lead:** 
- **Developers:** 
- **Designers:** 

## 📋 Phases & Milestones
### Phase 1: Planning
- [ ] Requirements gathering
- [ ] Technical specification
- [ ] Resource allocation

### Phase 2: Development
- [ ] 
- [ ] 
- [ ] 

### Phase 3: Testing & Launch
- [ ] Testing
- [ ] Deployment
- [ ] Launch

## 🛑 Risks & Mitigation
- **Risk:** | **Mitigation:** 
- **Risk:** | **Mitigation:** 

## 📚 Resources & Links
- 
- ''',
          type: NoteType.text,
          tags: ['project', 'planning', 'work'],
        ),

        // Learning Templates
        NoteTemplate(
          name: 'Study Notes',
          description: 'Structured template for study notes',
          emoji: '📚',
          color: const Color(0xFFA29BFE),
          content: '''# Study Notes: [Subject/Topic]

**Date:** ${DateTime.now().toString().split(' ')[0]}
**Source:** [Book/Course/Article]
**Chapter/Section:** 

## 🎯 Learning Objectives
- 
- 
- 

## 📝 Key Concepts
### Concept 1: [Name]
- Definition: 
- Example: 
- Application: 

### Concept 2: [Name]
- Definition: 
- Example: 
- Application: 

## 💡 Important Formulas/Rules
- 
- 
- 

## 🔗 Connections
How this relates to previous learning:
- 
- 

## ❓ Questions for Review
- [ ] 
- [ ] 
- [ ] 

## 📖 Summary
Key takeaways from this study session:
- 
- 
- 

## 📅 Next Steps
- [ ] Review in 1 day
- [ ] Practice problems
- [ ] Research further: ''',
          type: NoteType.text,
          tags: ['study', 'learning', 'notes'],
        ),

        // Travel Templates
        NoteTemplate(
          name: 'Travel Planner',
          description: 'Complete travel planning checklist',
          emoji: '✈️',
          color: const Color(0xFF00CEC9),
          content: '''# Travel Plan: [Destination]

**Departure:** 
**Return:** 
**Duration:** 
**Travelers:** 

## 📋 Pre-Travel Checklist
- [ ] Book flights
- [ ] Reserve accommodation
- [ ] Travel insurance
- [ ] Passport/Visa check
- [ ] Vaccinations (if needed)
- [ ] Currency exchange
- [ ] Travel adapters
- [ ] Notify bank of travel

## 🏨 Accommodation
**Hotel/Airbnb:** 
**Address:** 
**Check-in:** 
**Check-out:** 
**Confirmation:** 

## ✈️ Transportation
**Outbound Flight:** 
**Return Flight:** 
**Local Transport:** 

## 🗺️ Itinerary
### Day 1: [Date]
- Morning: 
- Afternoon: 
- Evening: 

### Day 2: [Date]
- Morning: 
- Afternoon: 
- Evening: 

## 📍 Places to Visit
- [ ] 
- [ ] 
- [ ] 

## 🍽️ Restaurants to Try
- 
- 
- 

## 🎁 Shopping List
- 
- 

## 📱 Important Contacts
- Hotel: 
- Embassy: 
- Emergency: 
- Local contact: 

## 💼 Packing List
### Clothes
- [ ] 
- [ ] 

### Electronics
- [ ] Phone charger
- [ ] Camera
- [ ] Power bank

### Documents
- [ ] Passport
- [ ] Travel insurance
- [ ] Hotel confirmations
- [ ] Flight tickets''',
          type: NoteType.checklist,
          tags: ['travel', 'planning', 'checklist'],
        ),

        // Health & Fitness Templates
        NoteTemplate(
          name: 'Workout Log',
          description: 'Track your fitness progress',
          emoji: '💪',
          color: const Color(0xFFE84393),
          content: '''# Workout Log - ${DateTime.now().toString().split(' ')[0]}

**Workout Type:** 
**Duration:** 
**Location:** 

## 🏋️ Exercises
### Exercise 1: [Name]
- Sets: 
- Reps: 
- Weight: 
- Rest: 

### Exercise 2: [Name]
- Sets: 
- Reps: 
- Weight: 
- Rest: 

### Exercise 3: [Name]
- Sets: 
- Reps: 
- Weight: 
- Rest: 

## 📊 Performance Metrics
- Energy Level (1-10): 
- Difficulty (1-10): 
- Overall Rating (1-10): 

## 💡 Notes
- Form tips: 
- Improvements: 
- Next workout focus: 

## 🎯 Goals for Next Session
- 
- 
- ''',
          type: NoteType.text,
          tags: ['fitness', 'workout', 'health'],
        ),

        // Recipe Template
        NoteTemplate(
          name: 'Recipe',
          description: 'Document your favorite recipes',
          emoji: '👩‍🍳',
          color: const Color(0xFFFFB800),
          content: '''# Recipe: [Recipe Name]

**Prep Time:** 
**Cook Time:** 
**Total Time:** 
**Servings:** 
**Difficulty:** ⭐⭐⭐

## 🛒 Ingredients
- 
- 
- 
- 
- 

## 👩‍🍳 Instructions
1. 
2. 
3. 
4. 
5. 

## 💡 Tips & Tricks
- 
- 
- 

## 🍽️ Serving Suggestions
- 
- 

## 📝 Notes
- Source: 
- Modifications: 
- Rating: ⭐⭐⭐⭐⭐
- Family feedback: 

## 🔄 Variations
- 
- ''',
          type: NoteType.text,
          tags: ['recipe', 'cooking', 'food'],
        ),

        // Goal Setting Template
        NoteTemplate(
          name: 'Goal Setting',
          description: 'SMART goal planning template',
          emoji: '🎯',
          color: const Color(0xFF55A3FF),
          content: '''# Goal: [Goal Name]

**Date Created:** ${DateTime.now().toString().split(' ')[0]}
**Target Date:** 
**Category:** [Personal/Professional/Health/Learning]

## 🎯 SMART Goal Definition
**Specific:** What exactly do you want to achieve?


**Measurable:** How will you measure progress?


**Achievable:** Is this goal realistic?


**Relevant:** Why is this goal important to you?


**Time-bound:** When will you achieve this?


## 📊 Success Metrics
- Metric 1: 
- Metric 2: 
- Metric 3: 

## 📋 Action Plan
### Week 1
- [ ] 
- [ ] 

### Week 2
- [ ] 
- [ ] 

### Week 3
- [ ] 
- [ ] 

### Week 4
- [ ] 
- [ ] 

## 🛑 Potential Obstacles
**Obstacle 1:** 
**Solution:** 

**Obstacle 2:** 
**Solution:** 

## 🎉 Rewards & Milestones
- 25% complete: 
- 50% complete: 
- 75% complete: 
- 100% complete: 

## 📈 Progress Tracking
- [ ] Week 1 review
- [ ] Week 2 review
- [ ] Week 3 review
- [ ] Week 4 review

## 📝 Reflection
What did you learn from pursuing this goal?


How has achieving this goal changed you?

''',
          type: NoteType.text,
          tags: ['goals', 'planning', 'personal-development'],
        ),

        // Book Review Template
        NoteTemplate(
          name: 'Book Review',
          description: 'Capture insights from books you read',
          emoji: '📖',
          color: const Color(0xFF81ECEC),
          content: '''# Book Review: [Book Title]

**Author:** 
**Pages:** 
**Genre:** 
**Date Finished:** ${DateTime.now().toString().split(' ')[0]}
**Rating:** ⭐⭐⭐⭐⭐

## 📝 Summary
Brief summary of the book:


## 💡 Key Takeaways
1. 
2. 
3. 
4. 
5. 

## 📚 Favorite Quotes
- "Quote 1" - Page #
- "Quote 2" - Page #
- "Quote 3" - Page #

## 🤔 My Thoughts
What did you like about this book?


What didn't you like?


How has this book changed your perspective?


## 🔗 Connections
How does this book relate to:
- Other books you've read: 
- Your personal experience: 
- Current events: 

## 🎯 Action Items
What will you do differently based on this book?
- [ ] 
- [ ] 
- [ ] 

## 📖 Similar Books to Read
- 
- 
- 

## 💭 Discussion Questions
For book clubs or personal reflection:
1. 
2. 
3. ''',
          type: NoteType.text,
          tags: ['book', 'review', 'reading', 'learning'],
        ),
      ];

  static List<Category> get defaultCategories => [
        Category(
          name: 'Work',
          emoji: '💼',
          color: const Color(0xFF6C5CE7),
          description: 'Professional tasks and projects',
          isDefault: true,
        ),
        Category(
          name: 'Personal',
          emoji: '🏠',
          color: const Color(0xFF00B894),
          description: 'Personal life and activities',
          isDefault: true,
        ),
        Category(
          name: 'Health',
          emoji: '💪',
          color: const Color(0xFFE17055),
          description: 'Health, fitness, and wellness',
          isDefault: true,
        ),
        Category(
          name: 'Learning',
          emoji: '📚',
          color: const Color(0xFFA29BFE),
          description: 'Education and skill development',
          isDefault: true,
        ),
        Category(
          name: 'Travel',
          emoji: '✈️',
          color: const Color(0xFF00CEC9),
          description: 'Travel plans and experiences',
          isDefault: true,
        ),
        Category(
          name: 'Ideas',
          emoji: '💡',
          color: const Color(0xFFFFD93D),
          description: 'Creative ideas and inspiration',
          isDefault: true,
        ),
        Category(
          name: 'Shopping',
          emoji: '🛒',
          color: const Color(0xFFE84393),
          description: 'Shopping lists and purchases',
          isDefault: true,
        ),
        Category(
          name: 'Recipes',
          emoji: '👩‍🍳',
          color: const Color(0xFFFF7675),
          description: 'Cooking recipes and meal ideas',
          isDefault: true,
        ),
      ];
}
