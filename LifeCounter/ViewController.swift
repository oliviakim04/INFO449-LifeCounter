import UIKit

class ViewController: UIViewController {

    @IBOutlet weak var playersStackView: UIStackView!
    @IBOutlet weak var playerRowTemplate: UIView!
    @IBOutlet weak var resultLabel: UILabel!
    @IBOutlet weak var addPlayerButton: UIButton!
    @IBOutlet weak var historyButton: UIButton!
    @IBOutlet weak var resetButton: UIButton!

    struct Player {
        var name: String
        var life: Int
    }

    var players: [Player] = []
    var gameStarted = false
    var history: [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        playerRowTemplate.isHidden = true
        startGame()
    }

    func startGame() {
        players = (1...4).map { Player(name: "Player \($0)", life: 20) }
        gameStarted = false
        addPlayerButton.isEnabled = true
        resultLabel.text = ""
        history = []
        reloadPlayers()
    }


    @IBAction func addPlayerTapped(_ sender: UIButton) {
        guard players.count < 8 else { return }
        let newPlayer = Player(name: "Player \(players.count + 1)", life: 20)
        players.append(newPlayer)
        let newRow = makeRow(for: newPlayer)
        playersStackView.addArrangedSubview(newRow)
    }


    @IBAction func resetTapped(_ sender: UIButton) {
        startGame()
    }


    func reloadPlayers() {
        playersStackView.arrangedSubviews
            .filter { $0 != playerRowTemplate }
            .forEach { $0.removeFromSuperview() }

        for player in players {
            let row = makeRow(for: player)
            playersStackView.addArrangedSubview(row)
        }
    }

    func makeRow(for player: Player) -> UIView {
        let newRow = playerRowTemplate.clone()
        newRow.isHidden = false

        let nameLabel = newRow.viewWithTag(1) as! UILabel
        let lifeLabel = newRow.viewWithTag(2) as! UILabel
        let plusButton = newRow.viewWithTag(3) as! UIButton
        let minusButton = newRow.viewWithTag(4) as! UIButton
        let amountField = newRow.viewWithTag(5) as! UITextField

        nameLabel.text = player.name
        lifeLabel.text = "\(player.life)"
        amountField.keyboardType = .numberPad
        if amountField.text?.isEmpty ?? true { amountField.text = "1" }

        
        nameLabel.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(nameTapped(_:)))
        nameLabel.addGestureRecognizer(tapGesture)

        
        plusButton.addAction(UIAction { [weak self] _ in
            self?.changeLife(forRow: newRow, amountField: amountField, lifeLabel: lifeLabel, increment: true)
        }, for: .touchUpInside)

        minusButton.addAction(UIAction { [weak self] _ in
            self?.changeLife(forRow: newRow, amountField: amountField, lifeLabel: lifeLabel, increment: false)
        }, for: .touchUpInside)

        return newRow
    }

    
    func changeLife(forRow row: UIView, amountField: UITextField, lifeLabel: UILabel, increment: Bool) {
        let amount = Int(amountField.text ?? "") ?? 1
        guard let nameLabel = row.viewWithTag(1) as? UILabel,
              let playerName = nameLabel.text,
              let index = players.firstIndex(where: { $0.name == playerName }) else { return }

        if increment {
            players[index].life += amount
            history.append("\(players[index].name) gained \(amount) life.")
        } else {
            players[index].life -= amount
            history.append("\(players[index].name) lost \(amount) life.")
        }

        lifeLabel.text = "\(players[index].life)"
        gameDidStart()
        checkForLoser(player: players[index])
    }


    
    @objc func nameTapped(_ sender: UITapGestureRecognizer) {
        guard let nameLabel = sender.view as? UILabel else { return }
        let currentName = nameLabel.text ?? ""

        let alert = UIAlertController(title: "Edit Name", message: "Enter a new name for this player", preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "Player Name"
            textField.text = currentName
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            guard let self = self, let newName = alert.textFields?.first?.text, !newName.isEmpty else { return }
            if let index = self.players.firstIndex(where: { $0.name == currentName }) {
                self.players[index].name = newName
            }
            nameLabel.text = newName
        })

        present(alert, animated: true)
    }

    
    func checkForLoser(player: Player) {
        for player in players where player.life <= 0 {
            resultLabel.text = "\(player.name) loses!"
            resultLabel.textColor = .systemRed
        }

        let alivePlayers = players.filter { $0.life > 0 }
        if alivePlayers.count <= 1 && gameStarted {
            showGameOver()
        }
    }

    func showGameOver() {
        let alert = UIAlertController(title: "Game Over!", message: "Press OK to reset the game.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            self.startGame()
        })
        present(alert, animated: true)
    }

   
    func gameDidStart() {
        if !gameStarted {
            gameStarted = true
            addPlayerButton.isEnabled = false
        }
    }

    
    @IBAction func showHistory(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let historyVC = storyboard.instantiateViewController(withIdentifier: "HistoryViewController") as? HistoryViewController else { return }
        historyVC.history = self.history
        self.present(historyVC, animated: true)
    }
}


extension UIView {
    func clone() -> UIView {
        let data = try! NSKeyedArchiver.archivedData(withRootObject: self, requiringSecureCoding: false)
        return try! NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(data) as! UIView
    }
}
