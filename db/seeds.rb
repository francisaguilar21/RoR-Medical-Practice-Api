# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

require 'json'

# Load treatment data from JSON file
treatment_data_path = Rails.root.join('data', 'treatment_data.json')

unless File.exist?(treatment_data_path)
  puts "Warning: treatment_data.json not found at #{treatment_data_path}"
  exit
end

data = JSON.parse(File.read(treatment_data_path))

puts "Seeding treatments..."
data['treatments'].each do |treatment_data|
  treatment = Treatment.find_or_initialize_by(code: treatment_data['code'])
  treatment.assign_attributes(
    name: treatment_data['name'],
    price: BigDecimal(treatment_data['price']),
    duration_minutes: treatment_data['duration_minutes']
  )

  if treatment.save
    puts "  ✓ #{treatment.code} - #{treatment.name}"
  else
    puts "  ✗ Failed to save #{treatment.code}: #{treatment.errors.full_messages.join(', ')}"
  end
end

puts "\nSeeding modifiers..."
data['modifiers'].each do |modifier_data|
  modifier = Modifier.find_or_initialize_by(code: modifier_data['code'])
  modifier.assign_attributes(
    name: modifier_data['name'],
    description: modifier_data['description'],
    price_adjustment: BigDecimal(modifier_data['price_adjustment'])
  )

  if modifier.save
    puts "  ✓ #{modifier.code} - #{modifier.name}"
  else
    puts "  ✗ Failed to save #{modifier.code}: #{modifier.errors.full_messages.join(', ')}"
  end
end

puts "\nSeeding complete!"
puts "Treatments: #{Treatment.count}"
puts "Modifiers: #{Modifier.count}"
