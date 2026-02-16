//
//  ContentView.swift
//  WordGarden
//
//  Created by Nick Collins on 2/5/26.
//

import SwiftUI
import AVFAudio

struct ContentView: View {
    private static let maximumGuesses = 8 //need to refer as Self.maximumGuesses
    @State private var wordsGuessed = 0
    @State private var wordsMissed = 0
    @State private var gameStatusMessage = "How Many Guesses to Uncover the Hidden Word?"
    @State private var currentWordIndex = 0 //index in wordsToGuess
    @State private var wordToGuess = ""
    @State private var revealedWord = ""
    @State private var lettersGuessed = ""
    @State private var guessesRemaining = maximumGuesses
    @State private var guessedLetter = ""
    @State private var imageName = "flower8"
    @State private var playAgainHidden = true
    @State private var playAgainButtonLabel = "Another Word?"
    @State private var audioPlayer: AVAudioPlayer!
    @FocusState private var textFieldIsFocused: Bool
    private let wordsToGuess = ["SWIFT", "DOG", "CAT"]
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading) {
                    Text("Words Guessed: \(wordsGuessed)")
                    Text("Words Missed: \(wordsMissed)")
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("Words to Guess: \(wordsToGuess.count - (wordsGuessed - wordsMissed))")
                    Text("Words in Game: \(wordsToGuess.count)")
                }
            }
            .padding(.horizontal)
            Spacer()
            Text(gameStatusMessage)
                .font(.title)
                .multilineTextAlignment(.center)
                .frame(height: 80)
                .minimumScaleFactor(0.5)
                .padding()
            
            //TODO: Switch to wordsToGuess[currentWordIndex]
            Text(revealedWord)
                .font(.title)
            
            if playAgainHidden {
                
                HStack {
                    TextField("", text: $guessedLetter)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 30)
                        .overlay {
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(.gray, lineWidth: 2)
                        }
                        .keyboardType(.asciiCapable)
                        .submitLabel(.done)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                        .onChange(of: guessedLetter) {
                            guessedLetter = guessedLetter.trimmingCharacters(in: .letters.inverted)
                            guard let lastChar = guessedLetter.last else {
                                return
                            }
                            guessedLetter = String(lastChar).uppercased()
                        }
                        .focused($textFieldIsFocused)
                        .onSubmit {
                            guard guessedLetter != "" else{
                                return
                            }
                            guessALetter()
                            updateGamePlay()
                        }
                            Button("Guess a letter") {
                                //TODO: Guess a letter action here
                                guessALetter()
                                updateGamePlay()
                            }
                            .buttonStyle(.bordered)
                            .tint(.mint)
                            .disabled(guessedLetter.isEmpty)
                        }
                } else {
                    Button(playAgainButtonLabel) {
                        if currentWordIndex == wordsToGuess.count {
                            currentWordIndex = 0
                            wordsGuessed = 0
                            wordsMissed = 0
                            playAgainButtonLabel = "Another Word?"
                        }
                        wordToGuess = wordsToGuess[currentWordIndex]
                        revealedWord = "_" + String(repeating: " _", count: wordToGuess.count-1)
                        lettersGuessed = ""
                        guessesRemaining = Self.maximumGuesses //bc maxguesses is static
                        imageName = "flower\(guessesRemaining)"
                        gameStatusMessage = "How Many Guesses to Uncover the Hidden Word"
                        playAgainHidden = true
                    }
                    .buttonStyle(.bordered)
                    .tint(.mint)
                }
                
                Spacer()
                
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .animation(.easeIn(duration: 0.75), value: imageName)
                
            }
                .ignoresSafeArea(edges: .bottom)
                .onAppear {
                    wordToGuess = wordsToGuess[currentWordIndex]
                    revealedWord = "_" + String(repeating: " _", count: wordToGuess.count-1)
                }
        }
    
    func guessALetter() {
        textFieldIsFocused = false
        lettersGuessed = lettersGuessed + guessedLetter
        revealedWord = wordToGuess.map { letter in
            lettersGuessed.contains(letter) ? "\(letter)" : "_"
        } .joined(separator: " ")

    }
    
    func updateGamePlay() {
        if !wordToGuess.contains(guessedLetter) {
            guessesRemaining -= 1
            imageName = "wilt\(guessesRemaining)"
            playSound(soundName: "incorrect")
            //delay to flower
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                imageName = "flower\(guessesRemaining)"
            }
        } else {
            playSound(soundName: "correct")
        }
        
        if !revealedWord.contains("_") {
            gameStatusMessage = "You Guessed It! It Took You \(lettersGuessed.count) Guesses to Guess the Word."
            wordsGuessed += 1
            currentWordIndex += 1
            playAgainHidden = false
            playSound(soundName: "word-guessed")
        } else if guessesRemaining == 0 {
            gameStatusMessage = "So Sorry, You're All Out of Guesses"
            wordsMissed += 1
            currentWordIndex += 1
            playAgainHidden = false
            playSound(soundName: "word-not-guessed")
        } else  { //keep guessing
            //TODO: redo with localstringkey and inflext
            gameStatusMessage = "You've Made \(lettersGuessed.count) Guess\(lettersGuessed.count == 1 ? "" : "es")"
        }
        
        if currentWordIndex == wordsToGuess.count {
            playAgainButtonLabel = "Restart Game?"
            gameStatusMessage = gameStatusMessage + "\nYou've Tried All the Words. Another Game?"
        }
        guessedLetter = ""

    }
    
    func playSound(soundName : String) {
        if audioPlayer != nil && audioPlayer.isPlaying {
            audioPlayer.stop()
        }
        guard let soundFile = NSDataAsset(name:soundName) else{
            print("😡you cant read this file!")
            return
        }
        do {
            audioPlayer = try AVAudioPlayer(data: soundFile.data)
            audioPlayer.play()
        } catch {
            print("angry error \(error.localizedDescription)")
        }
        
    }
    
}
    
    #Preview {
        ContentView()
    }

