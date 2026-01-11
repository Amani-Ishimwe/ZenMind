import SwiftUI

struct LibraryView: View {
    @EnvironmentObject var viewModel: ContentViewModel
    @State private var searchText = ""
    @State private var selectedCategory: MeditationCategory? = nil
    @State private var selectedMeditation: Meditation?
    
    let columns = [
        GridItem(.flexible(), spacing: 15),
        GridItem(.flexible(), spacing: 15)
    ]
    
    var filteredMeditations: [Meditation] {
        viewModel.meditations.filter { meditation in
            let matchesSearch = searchText.isEmpty || meditation.title.localizedCaseInsensitiveContains(searchText)
            let matchesCategory = selectedCategory == nil || meditation.category == selectedCategory
            return matchesSearch && matchesCategory
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Category Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            CategoryChip(title: "All", isSelected: selectedCategory == nil) {
                                selectedCategory = nil
                            }
                            
                            ForEach(MeditationCategory.allCases, id: \.self) { category in
                                CategoryChip(title: category.rawValue, isSelected: selectedCategory == category) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Grid
                    LazyVGrid(columns: columns, spacing: 15) {
                        ForEach(filteredMeditations) { meditation in
                            MeditationCard(meditation: meditation)
                                .onTapGesture {
                                    selectedMeditation = meditation
                                }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(Color.zenBeige.ignoresSafeArea())
            .navigationTitle("Library")
            .searchable(text: $searchText, prompt: "Search meditations...")
            .sheet(item: $selectedMeditation) { meditation in
                MeditationPlayerView(meditation: meditation)
            }
        }
    }
}

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.zenTeal : Color.white)
                .foregroundColor(isSelected ? .white : .zenText)
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
    }
}
