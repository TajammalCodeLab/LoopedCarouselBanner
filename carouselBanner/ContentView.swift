//
//  ContentView.swift
//  carouselBanner
//
//  Created by SID on 28/01/2026.
//

import SwiftUI

struct PhotosData: Identifiable {
  let id = UUID()
  let text: String
}

struct PhotoCarouselView: View {
  @State private var photoAryStrig: [PhotosData] = [.init(text: "img1"),
                                                    .init(text: "img2"),
                                                    .init(text: "img3"),
                                                    .init(text: "img1"),
                                                    .init(text: "img2")]
  @State private var dragOffset: CGSize = .zero
  private let swipeThreshold: CGFloat = 40
  
  var body: some View {
    HStack {
      ForEach(Array(photoAryStrig.enumerated()), id: \.element.id) { index,photo in
        imageCard(for: index, photo.text)
          .scaleEffect(calculateScale(for: index))
          .animation(.smooth, value: dragOffset)
          .gesture(index == 2 ? dragGesture() : nil)
      }
      
    }
    .padding(.horizontal, 20)
    
  }
  private func moveLeft() {
    let first = photoAryStrig.removeFirst()
    photoAryStrig.append(first)
  }
  
  private func moveRight() {
    let last = photoAryStrig.removeLast()
    photoAryStrig.insert(last, at: 0)
  }
  
  private func calculateScale(for index: Int) -> CGFloat {
    let centerIndex = 2
    let distance = abs(index - centerIndex)
    let scaleStep: CGFloat = 0.08
    return max(1.0 - CGFloat(distance) * scaleStep, 0.7)
  }
  // when dragging left to right or right to left from middle image
  private func calculateWidth(for index: Int) -> CGFloat {
    let progress = dragProgress()
    switch index {
    case 2:
      return 233 - (233 - 56) * progress
    case 3:
      return dragOffset.width > 0 ? 56 : (56 + (233 - 56) * progress)
    case 1:
      return dragOffset.width > 0 ? (56 + (233 - 56) * progress) : 56
    default:
      return 56
    }
  }
  
  private func dragProgress() -> CGFloat {
    let raw = min(abs(dragOffset.width) / swipeThreshold, 1)
    return 1 - pow(1 - raw, 3) // easeOut
  }
  
  
  
  
  private func dragGesture() -> some Gesture {
    DragGesture()
      .onChanged { value in
        dragOffset = CGSize(width: value.translation.width, height: 0)
      }
      .onEnded { value in
        
        if value.translation.width < -swipeThreshold {
          moveLeft()
        } else if value.translation.width > swipeThreshold {
            moveRight()
        }
        dragOffset = .zero
        
      }
  }
  private func zIndex(for index: Int) -> Double {
      let center = 2
      let distance = abs(index - center)
      return Double(10 - distance)
  }

  
  private func imageCard(for index: Int,_ image: String) -> some View {
    Image(image)
      .resizable()
      .aspectRatio(contentMode: .fill)
      .frame(width: calculateWidth(for: index), height: 216)
      .clipShape(RoundedRectangle(cornerRadius: 10))
      .contentShape(Rectangle()) // ← full hit area
      .offset(x: index == 2 ? centerOffset() : 0)
      .zIndex(zIndex(for: index)) // ← add this
      .overlay {
        if index == 2 && dragOffset == .zero {
          overlayView()
            .allowsHitTesting(true) // button still works
        }
      }
  }
  
  private func centerOffset() -> CGFloat {
    dragOffset.width * 0.25
  }
  
  private func overlayView() -> some View {
    VStack {
      Spacer()
      Button {
        
      } label: {
        ZStack {
          RoundedRectangle(cornerRadius: 8)
            .fill(.blue)
            .overlay {
              RoundedRectangle(cornerRadius: 8)
                .stroke(.white, lineWidth: 2)
            }
          Text("Try Now!")
            .foregroundStyle(.white)
            .font(.system(size: 12, weight: .semibold))
          
          
        }
        .frame(width: 137, height: 40)
      }
    }
    .offset(y: 20)
    
  }
}

#Preview {
  PhotoCarouselView()
}
