//
//  ViewController.swift
//  dazagoruikoPW1
//
//  Created by Даниил on 13.09.2025.
//

import UIKit

class ViewController: UIViewController {
    // MARK: - Константы
    private enum Constants {
        // Анимация
        static let animationDuration: TimeInterval = 0.5
        static let maxCornerRadius: CGFloat = 25
        static let minCornerRadius: CGFloat = 0
        static let pixelCornerRadius: CGFloat = 10
        // Елка
        static let pixelSize: CGFloat = 23
        static let treeDistance: CGFloat = 50
        static let treeLevels: [Int] = [1, 3, 5, 7]
        // Цвета
        static let greenColor = UIColor(red: 0.0, green: 0.7, blue: 0.2, alpha: 1.0)
        static let brownColor = UIColor(red: 0.4, green: 0.2, blue: 0.0, alpha: 1.0)
    }
    @IBOutlet weak var view3: UIView!
    @IBOutlet weak var view2: UIView!
    @IBOutlet weak var view1: UIView!
    var pixelViews: [UIView] = []
    override func viewDidLoad() {
        super.viewDidLoad()
        //Рисуем елочку, а также меняем цвета у вьюшек и ух закругленность(цвет елки решил только при нажатии на кнопку менять, чтобы сразу каши не было)
        drawChristmasTree()
        let colors = getUniqueColors(count: 3)
        view1.backgroundColor = colors[0]
        view1.layer.cornerRadius = .random(in: Constants.minCornerRadius...Constants.maxCornerRadius)
        view2.backgroundColor = colors[1]
        view2.layer.cornerRadius = .random(in: Constants.minCornerRadius...Constants.maxCornerRadius)
        view3.backgroundColor = colors[2]
        view3.layer.cornerRadius = .random(in: Constants.minCornerRadius...Constants.maxCornerRadius)
    }
    // MARK: - Обработчик событий
    @IBAction func buttonWasPressed(_ sender: Any) {
        let button = sender as? UIButton
        button?.isEnabled = false
        let colors = getUniqueColors(count: 3)
        let treeColors = getUniqueColors(count: pixelViews.count)
        UIView.animate(
            withDuration: Constants.animationDuration,
            animations: {
                self.view1.backgroundColor = colors[0]
                self.view1.layer.cornerRadius = .random(in: Constants.minCornerRadius...Constants.maxCornerRadius)
                self.view2.backgroundColor = colors[1]
                self.view2.layer.cornerRadius = .random(in: Constants.minCornerRadius...Constants.maxCornerRadius)
                self.view3.backgroundColor = colors[2]
                self.view3.layer.cornerRadius = .random(in: Constants.minCornerRadius...Constants.maxCornerRadius)
                for (index, pixel) in self.pixelViews.enumerated() {
                    pixel.backgroundColor = treeColors[index]
                    pixel.layer.cornerRadius = .random(in: Constants.minCornerRadius...Constants.pixelCornerRadius)
                    pixel.layer.borderWidth = 1
                    pixel.layer.borderColor = UIColor.black.cgColor
                }
            },
            completion: { _ in
                button?.isEnabled = true
            }
        )
    }
    //MARK: - Уникальные цвета с HEX
    func getUniqueColors(count: Int) -> [UIColor] {
        var uniqueColors: [UIColor] = []
        var hexSet = Set<String>()
        while uniqueColors.count < count {
            // Генерируем случайный HEX
            let hexString = String(format: "%06X", Int.random(in: 0...0xFFFFFF))
            if !hexSet.contains(hexString) {
                if let color = UIColor(hex: hexString) {
                    uniqueColors.append(color)
                    hexSet.insert(hexString)
                }
            }
        }
        return uniqueColors
    }
    // MARK: - Рисование елки
    func drawChristmasTree() {
        let centerX = view.frame.maxX / 2
        let treeY = view3.frame.maxY + Constants.treeDistance
        // Создаем елочку со стволом
        var yOffset: CGFloat = 0
        for (index, width) in Constants.treeLevels.enumerated() {
            createTreeLevel(centerX: centerX, startY: treeY + yOffset, width: width, color: Constants.greenColor)
            yOffset += Constants.pixelSize
            // Добавляем коричневый корень после каждого уровня (кроме последнего)
            if index < Constants.treeLevels.count - 1 {
                createTreeLevel(centerX: centerX, startY: treeY + yOffset, width: 1, color: Constants.brownColor)
                yOffset += Constants.pixelSize
            }
        }
        // Добавляем ствол
        createTreeLevel(centerX: centerX, startY: treeY + yOffset, width: 1, color: Constants.brownColor)
        createTreeLevel(centerX: centerX, startY: treeY + yOffset + Constants.pixelSize, width: 1, color: Constants.brownColor)
    }
    //MARK: - Доп функция для рисования елки
    func createTreeLevel(centerX: CGFloat, startY: CGFloat, width: Int, color: UIColor) {
        for i in 0..<width {
            let pixel = UIView()
            let offset = CGFloat(width - 1) * Constants.pixelSize / 2
            let xPosition = centerX - offset + CGFloat(i) * Constants.pixelSize
            pixel.frame = CGRect(
                x: xPosition,
                y: startY,
                width: Constants.pixelSize,
                height: Constants.pixelSize
            )
            pixel.layer.cornerRadius = 0
            pixel.layer.borderWidth = 1
            pixel.layer.borderColor = UIColor.black.cgColor
            pixel.backgroundColor = color
            view.addSubview(pixel)
            pixelViews.append(pixel)
        }
    }
}
extension UIColor {
    // Конвертируем HEX строку в UIColor
    convenience init?(hex: String) {
        var hexString = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        // Убираем # если есть
        if hexString.hasPrefix("#") {
            hexString.removeFirst()
        }
        // Проверяем что строка подходящая
        guard hexString.count == 6 else { return nil }
        var rgbValue: UInt64 = 0
        Scanner(string: hexString).scanHexInt64(&rgbValue)
        // Конвертируем в sRGB
        let red = CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgbValue & 0x0000FF) / 255.0
        
        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
    // Генерируем случайный HEX цвет
    static func randomHexColor() -> UIColor {
        let hexString = String(format: "%06X", Int.random(in: 0...0xFFFFFF))
        return UIColor(hex: hexString) ?? UIColor(
            red: CGFloat.random(in: 0...1),
            green: CGFloat.random(in: 0...1),
            blue: CGFloat.random(in: 0...1),
            alpha: 1.0
        )
    }
}
