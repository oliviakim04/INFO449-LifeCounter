//
//  ViewController.swift
//  LifeCounter
//
//  Created by Olivia Kim on 2/1/26.
//

import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }
    
    // Labels
    @IBOutlet weak var player1LifeLabel: UILabel!
    @IBOutlet weak var player2LifeLabel: UILabel!
    @IBOutlet weak var resultLabel: UILabel!

    @IBAction func player1Increment1(_ sender: UIButton) {
        player1Life += 1
        updateLifeLabels()
    }
    @IBAction func player1Decrement1(_ sender: UIButton) {
        player1Life -= 1
        updateLifeLabels()
    }
    @IBAction func player1Increment5(_ sender: UIButton) {
        player1Life += 5
        updateLifeLabels()
    }
    @IBAction func player1Decrement5(_ sender: UIButton) {
        player1Life -= 5
        updateLifeLabels()
    }

    // player 2 buttons
    @IBAction func player2Increment1(_ sender: UIButton) {
        player2Life += 1
        updateLifeLabels()
    }
    @IBAction func player2Decrement1(_ sender: UIButton) {
        player2Life -= 1
        updateLifeLabels()
    }
    @IBAction func player2Increment5(_ sender: UIButton) {
        player2Life += 5
        updateLifeLabels()
    }
    @IBAction func player2Decrement5(_ sender: UIButton) {
        player2Life -= 5
        updateLifeLabels()
    }

    var player1Life = 20
    var player2Life = 20
    

    func updateLifeLabels() {
        player1LifeLabel.text = "\(player1Life)"
        player2LifeLabel.text = "\(player2Life)"

        if player1Life <= 0 {
            resultLabel.text = "Player 1 LOSES!"
        } else if player2Life <= 0 {
            resultLabel.text = "Player 2 LOSES!"
        } else {
            resultLabel.text = "" 
        }
    }



}

