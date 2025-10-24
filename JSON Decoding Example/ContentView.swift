//
//  ContentView.swift
//  JSON Decoding Example
//
//  Created by Komeno on 2025/10/24.
//

import SwiftUI
import SwiftData

@Model
class Vegetable: Decodable {
    var id: Int
    var name: String
    var body: String
    
    init(id: Int, name: String, body: String) {
        self.id = id
        self.name = name
        self.body = body
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, name, body
    }
    
    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.id = try container.decode(Int.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.body = try container.decode(String.self, forKey: .body)
    }
}

struct ContentView: View {
    @Query private var vegetables: [Vegetable]
    @Environment(\.modelContext) private var context
    
    func loadVegetables() -> [Vegetable] {
        guard let url = Bundle.main.url(forResource: "vegetables", withExtension: "json")
        else {
            print("Could not find vegetables.json in the bundle.")
            return []
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let vegetables = try decoder.decode([Vegetable].self, from: data)
            return vegetables
        } catch {
            print("Failed to load or decode vegetables.json: \(error).")
            return []
        }
    }
    
    var body: some View {
        List(vegetables) { vegetable in
            VStack(alignment: .leading) {
                Text(vegetable.name)
                    .font(.headline)
                Text(vegetable.body)
            }
        }.task {
            
            if self.vegetables.isEmpty {
                let vegetables = loadVegetables()
                
                for vegetable in vegetables {
                    context.insert(vegetable)
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Vegetable.self, inMemory: true)
}
