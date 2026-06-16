import SwiftUI


struct AestheticItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let category: String
    let imageUrl: String
    let description: String
    let creator: String
}

struct ContentView: View {
    // Smart State Management
    @State private var selectedCategory: String = "Tümü"
    @State private var searchText: String = ""
    @State private var favorites: Set<UUID> = []
    @State private var selectedItem: AestheticItem? = nil
    @State private var isNightMode: Bool = false
    
    // Curated high-quality interior & architecture photography items
    let items: [AestheticItem] = [
        AestheticItem(
            title: "Minimalist Pavilion",
            subtitle: "Beton ve suyun mükemmel dengesi.",
            category: "Minimalist",
            imageUrl: "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1200&q=80",
            description: "Doğal ışık ile brütal beton kütlelerin durgun su yüzeyindeki yansımasıyla oluşan, dinginliğin mimari bir dille ifadesi.",
            creator: "Studio Ando"
        ),
        AestheticItem(
            title: "Brutalist Gallery",
            subtitle: "Ham dokuların modern şiirselliği.",
            category: "Brütalist",
            imageUrl: "https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1200&q=80",
            description: "Brütal mimarinin en güçlü örneklerinden esinlenen, ham beton yüzeyler ile dramatik ışık gölge oyunlarının buluştuğu galeri alanı.",
            creator: "Elena Rostova"
        ),
        AestheticItem(
            title: "Bauhaus Geometry",
            subtitle: "Formun fonksiyonla estetik dansı.",
            category: "Bauhaus",
            imageUrl: "https://images.unsplash.com/photo-1541701494587-cb58502866ab?auto=format&fit=crop&w=1200&q=80",
            description: "Dengeli geometrik bölmeler, birincil renk tonları ve kusursuz asimetri ile hayat bulan modern Bauhaus kompozisyonu.",
            creator: "Walter M."
        ),
        AestheticItem(
            title: "Organic Curve",
            subtitle: "Doğadan ilham alan akıcı hatlar.",
            category: "Organik",
            imageUrl: "https://images.unsplash.com/photo-1507652313519-d4e9174996dd?auto=format&fit=crop&w=1200&q=80",
            description: "Akıcı çizgiler ve ahşabın sıcaklığıyla tasarlanmış, doğadaki mikroskopik dalgaları andıran modern heykel sanatı ve mobilya tasarımı.",
            creator: "Nika Zupanc"
        )
    ]
    
    let categories = ["Tümü", "Minimalist", "Brütalist", "Bauhaus", "Organik"]
    
    // Computed property to automatically filter items based on state changes
    var filteredItems: [AestheticItem] {
        items.filter { item in
            let matchesCategory = (selectedCategory == "Tümü" || item.category == selectedCategory)
            let matchesSearch = searchText.isEmpty || item.title.localizedCaseInsensitiveContains(searchText) || item.subtitle.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesSearch
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Smooth background transition based on night mode state
                (isNightMode ? Color(red: 0.08, green: 0.08, blue: 0.08) : Color(red: 0.98, green: 0.98, blue: 0.96))
                    .ignoresSafeArea()
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 25) {
                        
                        // Header Bar
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(getFormattedDate())
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .bold()
                                Text("Aesthetic World")
                                    .font(.system(.largeTitle, design: .serif))
                                    .fontWeight(.bold)
                                    .foregroundColor(isNightMode ? .white : .black)
                            }
                            Spacer()
                            
                            // Dark Mode Switch Button
                            Button(action: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                    isNightMode.toggle()
                                }
                            }) {
                                Image(systemName: isNightMode ? "sun.max.fill" : "moon.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(isNightMode ? .yellow : .black)
                                    .padding(12)
                                    .background(isNightMode ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.horizontal)
                        
                        // Smart Search Bar
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                            TextField("İlham verici tasarımlar arayın...", text: $searchText)
                                .foregroundColor(isNightMode ? .white : .black)
                            if !searchText.isEmpty {
                                Button(action: { searchText = "" }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        .padding(14)
                        .background(isNightMode ? Color.white.opacity(0.08) : Color.black.opacity(0.04))
                        .cornerRadius(15)
                        .padding(.horizontal)
                        
                        // Category Filters (Chips)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(categories, id: \.self) { category in
                                    CategoryButton(
                                        title: category,
                                        isSelected: selectedCategory == category,
                                        isNightMode: isNightMode
                                    ) {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            selectedCategory = category
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Öne Çıkanlar")
                                .font(.system(.title2, design: .serif))
                                .fontWeight(.bold)
                                .foregroundColor(isNightMode ? .white : .black)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 20) {
                                    ForEach(filteredItems) { item in
                                        GeometryReader { geometry in
                                            HighlightCardView(item: item, isNightMode: isNightMode, favorites: $favorites)
                                                // Dynamic Parallax calculated 3D tilt effect on horizontal scroll
                                                .rotation3DEffect(
                                                    Angle(degrees: Double((geometry.frame(in: .global).minX - 20) / -20)),
                                                    axis: (x: 0.0, y: 1.0, z: 0.0)
                                                )
                                                .onTapGesture {
                                                    selectedItem = item
                                                }
                                        }
                                        .frame(width: 280, height: 380)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                            .frame(height: 400)
                        }
                        
                        
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Arşiv")
                                .font(.system(.title2, design: .serif))
                                .fontWeight(.bold)
                                .foregroundColor(isNightMode ? .white : .black)
                                .padding(.horizontal)
                            
                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], spacing: 16) {
                                ForEach(filteredItems) { item in
                                    GridCardView(item: item, isNightMode: isNightMode)
                                        .onTapGesture {
                                            selectedItem = item
                                        }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
            }
            
            .sheet(item: $selectedItem) { item in
                DetailView(item: item, isNightMode: isNightMode, favorites: $favorites)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        }
    }
    
    private func getFormattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: Date()).uppercased()
    }
}


struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let isNightMode: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? (isNightMode ? .white : .black) : (isNightMode ? Color.white.opacity(0.1) : Color.black.opacity(0.04)))
                .foregroundColor(isSelected ? (isNightMode ? .black : .white) : (isNightMode ? .gray : .secondary))
                .clipShape(Capsule())
        }
    }
}


struct HighlightCardView: View {
    let item: AestheticItem
    let isNightMode: Bool
    @Binding var favorites: Set<UUID>
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
           
            AsyncImage(url: URL(string: item.imageUrl)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .frame(width: 280, height: 380)
            .clipped()
            .cornerRadius(24)
            
            
            LinearGradient(
                colors: [.clear, .black.opacity(0.85)],
                startPoint: .top,
                endPoint: .bottom
            )
            .cornerRadius(24)
            
           
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(item.category.uppercased())
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.25))
                        .clipShape(Capsule())
                    
                    Spacer()
                    
                    
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            if favorites.contains(item.id) {
                                favorites.remove(item.id)
                            } else {
                                favorites.insert(item.id)
                            }
                        }
                    }) {
                        Image(systemName: favorites.contains(item.id) ? "bookmark.fill" : "bookmark")
                            .foregroundColor(favorites.contains(item.id) ? .orange : .white)
                            .font(.system(size: 14, weight: .bold))
                            .padding(8)
                            .background(Color.black.opacity(0.4))
                            .clipShape(Circle())
                    }
                }
                
                Spacer()
                
                Text(item.title)
                    .font(.system(.title3, design: .serif))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(item.subtitle)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(18)
        }
    }
}


struct GridCardView: View {
    let item: AestheticItem
    let isNightMode: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: URL(string: item.imageUrl)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .frame(height: 150)
            .clipped()
            .cornerRadius(16)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(isNightMode ? .white : .black)
                Text(item.creator)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 4)
        }
    }
}


struct DetailView: View {
    let item: AestheticItem
    let isNightMode: Bool
    @Binding var favorites: Set<UUID>
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            (isNightMode ? Color(red: 0.08, green: 0.08, blue: 0.08) : Color.white)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ZStack(alignment: .topTrailing) {
                        AsyncImage(url: URL(string: item.imageUrl)) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Color.gray.opacity(0.2)
                        }
                        .frame(height: 300)
                        .clipped()
                        
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title)
                                .foregroundColor(.white)
                                .shadow(radius: 4)
                                .padding()
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 15) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.category.uppercased())
                                    .font(.caption)
                                    .bold()
                                    .foregroundColor(.orange)
                                Text(item.title)
                                    .font(.system(.title, design: .serif))
                                    .fontWeight(.bold)
                                    .foregroundColor(isNightMode ? .white : .black)
                                Text("Tasarımcı: \(item.creator)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                            
                            
                            Button(action: {
                                withAnimation(.spring()) {
                                    if favorites.contains(item.id) {
                                        favorites.remove(item.id)
                                    } else {
                                        favorites.insert(item.id)
                                    }
                                }
                            }) {
                                Image(systemName: favorites.contains(item.id) ? "bookmark.fill" : "bookmark")
                                    .foregroundColor(favorites.contains(item.id) ? .orange : (isNightMode ? .white : .black))
                                    .font(.title3)
                                    .padding(10)
                                    .background(isNightMode ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                                    .clipShape(Circle())
                            }
                        }
                        
                        Divider()
                        
                        Text("Yaratıcı Süreç")
                            .font(.headline)
                            .foregroundColor(isNightMode ? .white : .black)
                        
                        Text(item.description)
                            .font(.body)
                            .foregroundColor(isNightMode ? .white.opacity(0.8) : .black.opacity(0.7))
                            .lineSpacing(4)
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
