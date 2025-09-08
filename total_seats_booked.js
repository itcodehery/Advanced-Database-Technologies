// Query to find the total number of seats booked per bus.
db.bookings.aggregate([
    {
        $group: {
            _id: "$bus_id",
            total_seats_booked: { $sum: "$seats_booked" }
        }
    }
]);

print("--------------------------------------------------");

// Query to calculate the total revenue generated per bus for confirmed bookings.
// It is assumed that the revenue is stored in the 'payment.amount' field.
db.bookings.aggregate([
  // Stage 1: Filter for confirmed bookings
  {
    $match: {
      status: "confirmed"
    }
  },
  // Stage 2: Group by bus_id and sum the payment.amount for each bus
  {
    $group: {
      _id: "$bus_id", // Group by the bus_id field
      total_revenue: { $sum: "$payment.amount" } // Calculate the total revenue by summing the payment.amount field
    }
  },
  // Stage 3: (Optional) Rename the _id field to bus_id for better readability
  {
    $project: {
      _id: 0, // Exclude the default _id field
      bus_id: "$_id", // Rename _id to bus_id
      total_revenue: 1 // Include the total_revenue field
    }
  }
]).pretty();

print("--------------------------------------------------");

// Query to count the unique routes for each passenger and sort by travel diversity.
db.bookings.aggregate([
    // Stage 1: Join with the 'buses' collection to get route information
    {
        $lookup: {
            from: "buses",
            localField: "bus_id",
            foreignField: "_id",
            as: "bus_details"
        }
    },
    // Stage 2: Deconstruct the 'bus_details' array
    {
        $unwind: "$bus_details"
    },
    // Stage 3: Group by passenger to collect unique routes
    {
        $group: {
            _id: "$passenger_id",
            unique_routes: {
                $addToSet: {
                    source: "$bus_details.source",
                    destination: "$bus_details.destination"
                }
            }
        }
    },
    // Stage 4: Join with the 'passengers' collection to get passenger names
    {
        $lookup: {
            from: "passengers",
            localField: "_id",
            foreignField: "_id",
            as: "passenger_details"
        }
    },
    // Stage 5: Deconstruct the 'passenger_details' array
    {
        $unwind: "$passenger_details"
    },
    // Stage 6: Project the desired fields and calculate travel diversity
    {
        $project: {
            _id: 0,
            passenger_name: "$passenger_details.name",
            travel_diversity: { $size: "$unique_routes" }
        }
    },
    // Stage 7: Sort by travel diversity in descending order
    {
        $sort: {
            travel_diversity: -1
        }
    }
]).pretty();