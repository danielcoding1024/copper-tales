//
//  CTScrollView.swift
//  WWDC2025
//
//  Created by bx11 on 2024/10/31.
//

import SwiftUI

enum CTScrollPosition {
  case top
  case middle(Direction)
  case bottom
  
  enum Direction {
    case up
    case down
  }
}

struct CTBounceDisabledScrollView<Content: View>: UIViewControllerRepresentable {
  @Binding var scrollPosition: CTScrollPosition
  var content: Content
  
  init(scrollPosition: Binding<CTScrollPosition>, @ViewBuilder content: () -> Content) {
    self._scrollPosition = scrollPosition
    self.content = content()
  }

  func makeUIViewController(context: Context) -> UIScrollViewController<Content> {
    let scrollViewController = UIScrollViewController(rootView: content)
    scrollViewController.scrollView.bounces = false // Disable bounce
    scrollViewController.scrollView.showsVerticalScrollIndicator = false
    scrollViewController.scrollView.showsHorizontalScrollIndicator = false
    scrollViewController.scrollView.delegate = context.coordinator
    return scrollViewController
  }

  func updateUIViewController(_ uiViewController: UIScrollViewController<Content>, context: Context) {
    uiViewController.hostingController.rootView = content
  }
  
  func makeCoordinator() -> Coordinator {
    return Coordinator(scrollPosition: $scrollPosition)
  }
  
  class Coordinator: NSObject, UIScrollViewDelegate {
    @Binding var scrollPosition: CTScrollPosition
    private var prevOffsetY: CGFloat = 0
    
    init(scrollPosition: Binding<CTScrollPosition>) {
      self._scrollPosition = scrollPosition
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
      let offsetY = scrollView.contentOffset.y
      let contentHeight = scrollView.contentSize.height
      let scrollViewHeight = scrollView.bounds.height

      if offsetY <= 0 {
        scrollPosition = .top
      } else if offsetY + scrollViewHeight >= contentHeight {
        scrollPosition = .bottom
      } else {
        // Determine scroll direction in the middle
        if offsetY > prevOffsetY {
          scrollPosition = .middle(.down)
        } else {
          scrollPosition = .middle(.up)
        }
      }

      // Update the previous offset for the next comparison
      prevOffsetY = offsetY
    }
  }
}

class UIScrollViewController<Content: View>: UIViewController {
  let scrollView = UIScrollView()
  let hostingController: UIHostingController<Content>
  weak var delegate: UIScrollViewDelegate?
  
  init(rootView: Content) {
    self.hostingController = UIHostingController(rootView: rootView)
    super.init(nibName: nil, bundle: nil)
    scrollView.delegate = delegate
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()

    scrollView.translatesAutoresizingMaskIntoConstraints = false
    hostingController.view.translatesAutoresizingMaskIntoConstraints = false

    view.addSubview(scrollView)
    scrollView.addSubview(hostingController.view)

    NSLayoutConstraint.activate([
      scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      scrollView.topAnchor.constraint(equalTo: view.topAnchor),
      scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

      hostingController.view.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
      hostingController.view.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
      hostingController.view.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
      hostingController.view.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
      hostingController.view.widthAnchor.constraint(equalTo: scrollView.widthAnchor) // For vertical scrolling
    ])
  }
  
  override func viewDidAppear(_ animated: Bool) {
      super.viewDidAppear(animated)

      // Ensure we scroll to the bottom once the view has appeared
      scrollToBottom()
  }

  private func scrollToBottom() {
      let bottomOffset = CGPoint(x: 0, y: scrollView.contentSize.height - scrollView.bounds.size.height)
      if bottomOffset.y > 0 {
        scrollView.setContentOffset(bottomOffset, animated: false)
      }
  }
}
