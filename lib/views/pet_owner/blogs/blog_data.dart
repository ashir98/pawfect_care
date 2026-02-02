// models/blog_article_model.dart
class BlogArticle {
  final String id;
  final String title;
  final String content;
  final String author;
  final DateTime publishDate;
  final String imageUrl;
  final String category;
  final int readTime; // in minutes
  final List<String> tags;

  BlogArticle({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.publishDate,
    required this.imageUrl,
    required this.category,
    required this.readTime,
    required this.tags,
  });

  // Static data with Markdown formatting
  static List<BlogArticle> get sampleArticles => [
    BlogArticle(
      id: '1',
      title: '10 Essential Tips for New Pet Owners',
      content: '''
# 10 Essential Tips for New Pet Owners

Welcoming a new pet into your home is an exciting journey filled with joy and responsibility. Whether you're adopting a playful puppy, a curious kitten, or any other furry friend, proper preparation is key to ensuring a smooth transition for both you and your new companion.

## 1. Pet-Proof Your Home
Before bringing your pet home, ensure your living space is safe. Secure electrical cords, remove toxic plants, and store cleaning supplies out of reach. Create a designated space with a comfortable bed, food, and water bowls.

## 2. Schedule a Vet Visit
Within the first week, schedule a comprehensive health check-up. Discuss vaccination schedules, spaying/neutering, and preventive care for fleas, ticks, and heartworms.

## 3. Establish a Routine
Pets thrive on consistency. Set regular feeding times, potty breaks, and exercise schedules. This helps them feel secure and accelerates training.

> **Pro Tip:** Consistency is key to successful pet parenting!

## 4. Quality Nutrition Matters
Invest in high-quality pet food appropriate for your pet's age, size, and breed. Consult your vet for dietary recommendations and avoid feeding human food that might be harmful.

**Recommended brands:**
- Royal Canin
- Hill's Science Diet
- Purina Pro Plan

## 5. Socialization is Crucial
Expose your pet to various environments, people, and other animals gradually. Positive early experiences help prevent behavioral issues later.

## 6. Training with Positive Reinforcement
Use reward-based training methods. Be patient and consistent with commands and house rules. Consider professional training classes for better results.

## 7. Regular Exercise and Mental Stimulation
Provide daily physical activity and interactive toys to keep your pet physically fit and mentally engaged. This prevents boredom and destructive behavior.

## 8. Grooming and Hygiene
Establish a grooming routine early. Regular brushing, nail trimming, and dental care are essential for your pet's health and comfort.

## 9. Microchipping and Identification
Ensure your pet has proper identification with a collar tag and consider microchipping for permanent identification.

## 10. Patience and Love
Building a strong bond takes time. Be patient during the adjustment period and shower your pet with love and positive attention.

Remember, every pet is unique. What works for one might not work for another. Stay observant, be flexible, and enjoy the wonderful journey of pet parenthood!
''',
      author: 'Dr. Sarah Johnson',
      publishDate: DateTime(2024, 1, 15),
      imageUrl: 'https://images.unsplash.com/photo-1543466835-00a7907e9de1?w=1000',
      category: 'Pet Care',
      readTime: 8,
      tags: ['pet care', 'beginners', 'training'],
    ),
    BlogArticle(
      id: '2',
      title: 'Understanding Your Cat\'s Behavior',
      content: '''
# Understanding Your Cat's Behavior

Cats are fascinating creatures with complex behaviors that often mystify their human companions. Understanding these behaviors is key to building a strong, harmonious relationship with your feline friend.

## Communication Through Body Language
Cats communicate primarily through body language. A raised tail indicates happiness and confidence, while a puffed-up tail signals fear or aggression. Slow blinking is a sign of trust and affection - try slow blinking back to show you mean no harm.

## The Meaning Behind Meows
Contrary to popular belief, adult cats primarily meow to communicate with humans, not other cats. Different meows can indicate:

- **Short meow:** Greeting
- **Multiple meows:** Excited greeting
- **Mid-pitch meow:** Asking for something
- **Long, drawn-out meow:** Demand for something
- **Low-pitch meow:** Complaint or displeasure

## Purring: More Than Just Happiness
While purring often indicates contentment, cats also purr when stressed, injured, or in pain. It's believed that purring vibrations may promote healing and reduce pain.

> *"Cats choose us; we don't own them."* - Kristin Cast

## Scratching: Natural Instinct
Scratching serves multiple purposes:
- Marks territory (through scent glands in paws)
- Stretches muscles
- Maintains claw health

**Provide appropriate scratching posts** to redirect this natural behavior.

## The Hunt and Play Connection
Even well-fed cats retain their hunting instincts. Play sessions that mimic hunting behavior (stalking, pouncing, capturing) provide essential mental and physical stimulation.

## Why Cats Knead
Kneading (making biscuits) is a comforting behavior from kittenhood when they kneaded their mother's belly to stimulate milk flow. Adult cats knead when they feel content and secure.

## Hiding and Solitude
Cats often seek quiet, enclosed spaces when stressed or unwell. Respect their need for alone time while ensuring they have safe hiding spots.

Understanding these behaviors will help you better meet your cat's needs and strengthen your bond. Remember, patience and observation are key to deciphering your cat's unique personality and preferences.
''',
      author: 'Michael Chen',
      publishDate: DateTime(2024, 1, 10),
      imageUrl: 'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=1000',
      category: 'Cat Behavior',
      readTime: 6,
      tags: ['cats', 'behavior', 'communication'],
    ),
    BlogArticle(
      id: '3',
      title: 'Dog Training: Positive Reinforcement Techniques',
      content: '''
# Dog Training: Positive Reinforcement Techniques

Positive reinforcement training is a scientifically proven method that focuses on rewarding desired behaviors rather than punishing unwanted ones. This approach builds trust and strengthens the bond between you and your dog.

## The Basics of Positive Reinforcement
Positive reinforcement means adding something pleasant immediately after a desired behavior occurs, making that behavior more likely to be repeated. This could be:

- 🍖 Treats
- 👍 Praise
- 🧸 Toys
- ❤️ Affection

## Timing is Everything
The reward must come within seconds of the desired behavior for your dog to make the connection. Use a marker word like "yes" or a clicker to precisely mark the correct behavior.

## Start with Basic Commands
Begin with simple commands like:

1. **Sit:** Hold a treat above your dog's nose and move it backward
2. **Stay:** Ask for a sit, then take a step back while saying "stay"
3. **Come:** Use a happy tone and reward enthusiastically when your dog approaches

## Keep Sessions Short and Positive
Training sessions should be 5-15 minutes long, depending on your dog's attention span. Always end on a positive note with a successful repetition.

## Use High-Value Rewards
Find what motivates your dog most. This could be small pieces of:

- Chicken
- Cheese
- Hot dogs
- Special toys

> **Tip:** Reserve these special rewards for challenging training situations.

## Gradual Progression
Increase difficulty slowly. Add distractions, increase duration, or practice in different environments only after your dog has mastered the behavior in a quiet setting.

## Problem-Solving with Positive Methods
For unwanted behaviors:

1. **Identify the cause** (boredom, fear, attention-seeking)
2. **Teach an alternative behavior**
3. **Manage the environment** to prevent rehearsal of bad habits
4. **Reward the behavior** you want to see

## Consistency is Key
Everyone in the household should use the same commands and reward system. Consistency helps your dog understand what's expected.

Remember, training should be fun for both you and your dog. Celebrate small victories and be patient. Every dog learns at their own pace, and the journey of training is just as important as the destination.
''',
      author: 'Emma Rodriguez',
      publishDate: DateTime(2024, 1, 5),
      imageUrl: 'https://images.unsplash.com/photo-1552053831-71594a27632d?w=1000',
      category: 'Dog Training',
      readTime: 10,
      tags: ['dog training', 'positive reinforcement', 'obedience'],
    ),
    BlogArticle(
      id: '4',
      title: 'Creating the Perfect Habitat for Your Pet Bird',
      content: '''
# Creating the Perfect Habitat for Your Pet Bird

Providing an optimal living environment is crucial for your bird's health and happiness. Birds have specific needs that must be met to ensure their well-being in captivity.

## Cage Selection and Placement
Choose the largest cage you can accommodate - your bird should be able to fully extend its wings and move freely. Bar spacing should be appropriate for your bird's size to prevent injury or escape.

**Place the cage in a social area** where your bird can observe family activities, but avoid:

- ☀️ Direct sunlight or drafts
- 🍳 Kitchens (fumes from cooking can be toxic)
- 🚶 High-traffic areas that might cause stress

## Essential Cage Accessories
- Multiple perches of different diameters and textures
- Food and water dishes (stainless steel is best)
- Toys for mental stimulation (rotate regularly)
- Cuttlebone or mineral block for beak health
- Separate sleeping cage or covered area for rest

## Environmental Enrichment
Birds are intelligent and need mental stimulation:

- Provide foraging opportunities (hide treats in toys)
- Offer puzzle toys and shreddable items
- Play bird-appropriate music or nature sounds
- Consider a companion bird if appropriate for the species

## Temperature and Lighting
Maintain consistent temperatures (65-80°F for most species). Provide full-spectrum lighting if natural sunlight isn't available, as this helps with vitamin D synthesis.

## Cleanliness and Hygiene
- **Daily:** Change food and water, wipe perches
- **Weekly:** Wash all dishes, clean cage bars
- **Monthly:** Deep clean entire cage with bird-safe disinfectant

## Out-of-Cage Time
Allow supervised out-of-cage time daily for exercise and socialization. Bird-proof the room by:

- Covering windows
- Removing toxic plants
- Ensuring ceiling fans are off
- Closing doors and windows

> **Safety First:** Always supervise your bird during out-of-cage time!

Creating the perfect habitat requires ongoing attention to your bird's changing needs. Observe your bird's behavior and adjust their environment accordingly. A happy, healthy bird will show curiosity, playfulness, and contentment in their well-designed home.
''',
      author: 'Dr. James Wilson',
      publishDate: DateTime(2023, 12, 28),
      imageUrl: 'https://images.unsplash.com/photo-1522926193341-e9ffd686c60f?w=1000',
      category: 'Bird Care',
      readTime: 7,
      tags: ['birds', 'habitat', 'care'],
    ),
    BlogArticle(
      id: '5',
      title: 'Senior Pet Care: Special Considerations',
      content: '''
# Senior Pet Care: Special Considerations

As our beloved pets age, their needs change significantly. Understanding these changes and adapting your care routine can help ensure your senior pet enjoys their golden years in comfort and good health.

## Recognizing the Signs of Aging
Pets are considered seniors at different ages:

| Species | Senior Age Range |
|---------|------------------|
| Large dogs | 5-6 years |
| Small dogs | 7-8 years |
| Cats | 7-10 years |

**Common signs of aging include:**
- Reduced activity and mobility
- Changes in sleep patterns
- Graying muzzle and coat changes
- Vision and hearing changes
- Cognitive changes

## Veterinary Care for Seniors
Senior pets should have veterinary check-ups every 6 months. These visits should include:

- Comprehensive blood work
- Urinalysis
- Blood pressure monitoring
- Dental examination
- Weight and body condition assessment

## Nutritional Needs
Senior pets often require:

- Lower calorie diets to prevent weight gain
- Higher quality protein to maintain muscle mass
- Joint supplements (glucosamine, chondroitin)
- Specialized diets for specific health conditions

## Mobility and Comfort
- Provide orthopedic bedding
- Use ramps or steps for furniture access
- Keep nails trimmed short
- Consider non-slip surfaces on slippery floors
- Gentle, regular exercise appropriate for their ability

## Cognitive Health
Signs of cognitive decline include:

- Disorientation
- Changes in social interactions
- Sleep-wake cycle disturbances
- House soiling

Mental stimulation through puzzle toys, training refreshers, and environmental enrichment can help maintain cognitive function.

## Quality of Life Considerations
Regularly assess your senior pet's quality of life considering:

- ✅ Pain management
- ✅ Mobility
- ✅ Appetite and hydration
- ✅ Happiness and engagement
- ✅ Basic functions

> **Golden Rule:** Work closely with your veterinarian to manage age-related conditions and make informed decisions about your pet's care.

Remember, senior pets have special needs but also special rewards. Their golden years can be some of the most precious time you spend together with proper care and attention.
''',
      author: 'Dr. Lisa Thompson',
      publishDate: DateTime(2023, 12, 20),
      imageUrl: 'https://images.unsplash.com/photo-1560807707-8cc77767d783?w=1000',
      category: 'Senior Pets',
      readTime: 9,
      tags: ['senior pets', 'health', 'care'],
    ),
  ];
}