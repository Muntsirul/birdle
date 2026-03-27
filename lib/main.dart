import 'package:birdle/game.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Align(
            alignment: Alignment.centerLeft,
            child: Text('Birdle'),
          ),
        ),
        body: const Center(child: GamePage()),
      ),
    );
  }
}

class Tile extends StatelessWidget {
  const Tile(this.letter, this.hitType, {super.key});

  final String letter;
  final HitType hitType;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.bounceIn,
      height: 60,
      width: 60,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        color: switch (hitType) {
          HitType.hit => Colors.green,
          HitType.partial => Colors.yellow,
          HitType.miss => Colors.grey,
          _ => Colors.white,
        },
      ),
      child: Center(
        child: Text(
          letter.toUpperCase(),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late Game _game;
  
  @override
  void initState() {
    super.initState();
    _game = Game();
    // Print the hidden word for testing (you can remove this later)
    print('Hidden word: ${_game.hiddenWord}');
  }

  void _handleSubmit(String guess) {
    print('Submitting guess: $guess'); // Debug print
    
    if (guess.length != 5) {
      print('Guess must be 5 letters');
      return;
    }
    
    if (!_game.isLegalGuess(guess)) {
      print('"$guess" is not a legal word');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"$guess" is not a valid word!')),
      );
      return;
    }
    
    setState(() {
      _game.guess(guess);
      print('Guess submitted! Guesses remaining: ${_game.guessesRemaining}');
      print('Did win: ${_game.didWin}');
      print('Did lose: ${_game.didLose}');
    });
    
    if (_game.didWin) {
      print('YOU WON!');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Congratulations! You won! 🎉')),
      );
    } else if (_game.didLose) {
      print('YOU LOST! Word was: ${_game.hiddenWord}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Game over! The word was: ${_game.hiddenWord}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          for (int i = 0; i < _game.numAllowedGuesses; i++)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int j = 0; j < 5; j++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.5, vertical: 2.5),
                    child: _buildTile(i, j),
                  )
              ],
            ),
          GuessInput(
            onSubmitGuess: _handleSubmit,
          ),
        ],
      ),
    );
  }
  
  Widget _buildTile(int row, int col) {
    if (row < _game.guesses.length && _game.guesses[row].isNotEmpty) {
      final letter = _game.guesses[row][col];
      return Tile(letter.char, letter.type);
    }
    return const Tile('', HitType.none);
  }
}

class GuessInput extends StatefulWidget {
  const GuessInput({super.key, required this.onSubmitGuess});
  
  final void Function(String) onSubmitGuess;

  @override
  State<GuessInput> createState() => _GuessInputState();
}

class _GuessInputState extends State<GuessInput> {
  final TextEditingController _textEditingController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  void _onSubmit() {
    final guess = _textEditingController.text.trim().toLowerCase();
    if (guess.isNotEmpty) {
      widget.onSubmitGuess(guess);
      _textEditingController.clear();
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              maxLength: 5,
              focusNode: _focusNode,
              autofocus: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(35)),
                ),
                counterText: '',
                hintText: 'Enter 5-letter word',
              ),
              controller: _textEditingController,
              onSubmitted: (String value) {
                _onSubmit();
              },
            ),
          ),
        ),
        IconButton(
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.arrow_circle_up, size: 48),
          onPressed: _onSubmit,
        ),
      ],
    );
  }
  
  @override
  void dispose() {
    _textEditingController.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}