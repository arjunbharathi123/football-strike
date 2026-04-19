import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/input.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/collisions.dart';
import 'package:flame/effects.dart';
import 'package:flutter/services.dart';
import 'dart:math';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Football Game',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/homepage_bg.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'FOOTBALL STRIKE',
                style: GoogleFonts.russoOne(
                  fontSize: 50,
                  color: Colors.white,
                  shadows: [
                    const Shadow(blurRadius: 10, color: Colors.blueAccent, offset: Offset(2, 2)),
                    const Shadow(blurRadius: 10, color: Colors.redAccent, offset: Offset(-2, -2)),
                  ],
                ),
              ),
              const SizedBox(height: 50),
              Text(
                'CHOOSE YOUR PLAYER',
                style: GoogleFonts.russoOne(fontSize: 24, color: Colors.white),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent.withAlpha(200),
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const GameScreen(userPlayerName: 'Messi', botPlayerName: 'Ronaldo'),
                    ),
                  );
                },
                child: Text('Play as MESSI', style: GoogleFonts.russoOne(fontSize: 24, color: Colors.white)),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.withAlpha(200),
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const GameScreen(userPlayerName: 'Ronaldo', botPlayerName: 'Messi'),
                    ),
                  );
                },
                child: Text('Play as RONALDO', style: GoogleFonts.russoOne(fontSize: 24, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GameScreen extends StatelessWidget {
  final String userPlayerName;
  final String botPlayerName;

  const GameScreen({super.key, required this.userPlayerName, required this.botPlayerName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget(
        game: FootballGame(userPlayerName: userPlayerName, botPlayerName: botPlayerName),
        initialActiveOverlays: const ['ExitButton', 'EmojiBox'],
        overlayBuilderMap: {
          'EmojiBox': (context, FootballGame game) {
            return SafeArea(
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: EmojiMenuOverlay(game: game),
                ),
              ),
            );
          },
          'ExitButton': (context, FootballGame game) {
            return SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.white, size: 40),
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => const HomePage()),
                      );
                    },
                  ),
                ),
              ),
            );
          },
          'GoalOverlay': (context, FootballGame game) {
            return Center(
              child: TweenAnimationBuilder(
                duration: const Duration(milliseconds: 500),
                tween: Tween<double>(begin: 0, end: 1),
                builder: (context, double value, child) {
                  return Transform.scale(
                    scale: value,
                    child: child,
                  );
                },
                child: const Text(
                  'GOAL!',
                  style: TextStyle(
                    fontSize: 80,
                    fontWeight: FontWeight.bold,
                    color: Colors.yellow,
                    shadows: [
                      Shadow(blurRadius: 10, color: Colors.red, offset: Offset(3, 3))
                    ],
                  ),
                ),
              ),
            );
          },
          'GameOver': (context, FootballGame game) {
            return Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      game.winnerMessage,
                      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => const HomePage()),
                        );
                      },
                      child: const Text('MainMenu', style: TextStyle(fontSize: 20)),
                    ),
                  ],
                ),
              ),
            );
          },
        },
      ),
    );
  }
}

class EmojiMenuOverlay extends StatefulWidget {
  final FootballGame game;
  const EmojiMenuOverlay({super.key, required this.game});

  @override
  State<EmojiMenuOverlay> createState() => _EmojiMenuOverlayState();
}

class _EmojiMenuOverlayState extends State<EmojiMenuOverlay> {
  bool isOpen = false;

  Widget emojiButton(String emoji) {
    return GestureDetector(
      onTap: () {
        widget.game.spawnEmoji(emoji, isUser: true);
        setState(() {
          isOpen = false; // close after sending
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle, border: Border.all(color: Colors.white24)),
        child: Text(emoji, style: const TextStyle(fontSize: 26)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isOpen)
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(25)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                emojiButton('😂'),
                emojiButton('😡'),
                emojiButton('😭'),
                emojiButton('😎'),
                emojiButton('🔥'),
              ],
            ),
          ),
        const SizedBox(width: 5),
        FloatingActionButton(
          mini: true,
          backgroundColor: Colors.white.withAlpha(200),
          onPressed: () {
            setState(() {
              isOpen = !isOpen;
            });
          },
          child: Icon(isOpen ? Icons.close : Icons.chat_bubble_outline, color: Colors.blueAccent),
        ),
      ],
    );
  }
}

class FootballGame extends FlameGame with HasCollisionDetection, TapCallbacks {
  final String userPlayerName;
  final String botPlayerName;

  FootballGame({required this.userPlayerName, required this.botPlayerName});

  late JoystickComponent joystick;
  late Player userPlayer;
  late BotPlayer bot;
  late Ball ball;

  int userScore = 0;
  int botScore = 0;
  String winnerMessage = '';
  
  bool isGoalPaused = false;
  double goalPauseTimer = 0;

  late TextComponent scoreText;
  late KickButton kickButton;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Background
    try {
      final bgSprite = await loadSprite('aerial-view-of-soccer-field.webp');
      add(SpriteComponent(
        sprite: bgSprite,
        size: size,
        anchor: Anchor.topLeft,
      ));
    } catch (e) {
      add(RectangleComponent(size: size, paint: Paint()..color = Colors.green.shade700));
    }

    add(RectangleComponent(
      position: Vector2(size.x / 2, size.y / 2),
      size: Vector2(size.x, 4),
      anchor: Anchor.center,
      paint: Paint()..color = Colors.white54,
    ));

    // Load Sprites for goals
    Sprite? goalSprite;
    try { goalSprite = await loadSprite('goal.png'); } catch (_) {}
    
    // Top Goal
    add(Goal(
      position: Vector2(size.x / 2, 25), 
      goalSize: Vector2(size.x * 0.4, 70), 
      isTop: true,
      sprite: goalSprite
    ));
    // Bottom Goal
    add(Goal(
      position: Vector2(size.x / 2, size.y - 25), 
      goalSize: Vector2(size.x * 0.4, 70), 
      isTop: false,
      sprite: goalSprite
    )..angle = pi); // rotate 180 degrees for bottom goal

    // Ball
    Sprite? ballSprite;
    try { ballSprite = await loadSprite('football.png'); } catch (_) {}
    ball = Ball(position: size / 2, ballSprite: ballSprite);
    add(ball);

    // Players
    Sprite? messiSprite;
    Sprite? ronaldoSprite;
    try { messiSprite = await loadSprite('messi.png'); } catch (_) {}
    try { ronaldoSprite = await loadSprite('ronaldo.png'); } catch (_) {}

    Sprite? userSprite = userPlayerName == 'Messi' ? messiSprite : ronaldoSprite;
    Sprite? botSprite = botPlayerName == 'Messi' ? messiSprite : ronaldoSprite;

    userPlayer = Player(
      playerName: userPlayerName,
      sprite: userSprite,
      startPosition: Vector2(size.x / 2, size.y * 0.75),
    );
    bot = BotPlayer(
      playerName: botPlayerName,
      sprite: botSprite,
      startPosition: Vector2(size.x / 2, size.y * 0.25),
      ball: ball,
    );
    
    add(userPlayer);
    add(bot);

    // Joystick
    final knobPaint = BasicPalette.blue.withAlpha(200).paint();
    final backgroundPaint = BasicPalette.blue.withAlpha(100).paint();
    joystick = JoystickComponent(
      knob: CircleComponent(radius: 20, paint: knobPaint),
      background: CircleComponent(radius: 50, paint: backgroundPaint),
      margin: const EdgeInsets.only(left: 40, bottom: 40),
    );
    add(joystick);

    // Kick Button
    kickButton = KickButton(
      margin: const EdgeInsets.only(right: 40, bottom: 40),
      onKick: () {
        _tryKick(userPlayer, ball, Vector2(0, -1));
      },
    );
    add(kickButton);

    // Score Text
    scoreText = TextComponent(
      text: '0 - 0',
      position: Vector2(50, size.y / 2),
      anchor: Anchor.center,
      angle: -pi / 2,
      textRenderer: TextPaint(
        style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
      ),
    );
    add(scoreText);
  }

  void _tryKick(PlayerComponent kicker, Ball ball, Vector2 defaultDir) {
    if (kicker.position.distanceTo(ball.position) < kicker.radius + ball.radius + 30) {
      Vector2 kickDir = (ball.position - kicker.position);
      if (kickDir.length == 0) kickDir = defaultDir;
      kickDir = kickDir.normalized();
      ball.velocity += kickDir * 900; // Increased kick power
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (overlays.isActive('GameOver')) return;

    if (isGoalPaused) {
      goalPauseTimer += dt;
      if (goalPauseTimer > 2.0) {
        isGoalPaused = false;
        overlays.remove('GoalOverlay');
        _resetPositions();
      }
      return; 
    }

    if (!joystick.delta.isZero()) {
      userPlayer.position.add(joystick.relativeDelta * userPlayer.speed * dt);
    }

    _constrainPlayer(userPlayer, isTopHalf: false);
    _constrainPlayer(bot, isTopHalf: true);
    
    _checkGoal();
  }

  void _constrainPlayer(PlayerComponent p, {required bool isTopHalf}) {
    if (p.position.x < p.radius) p.position.x = p.radius;
    if (p.position.x > size.x - p.radius) p.position.x = size.x - p.radius;

    if (isTopHalf) {
      if (p.position.y < p.radius) p.position.y = p.radius;
      if (p.position.y > size.y / 2 - p.radius) p.position.y = size.y / 2 - p.radius;
    } else {
      if (p.position.y < size.y / 2 + p.radius) p.position.y = size.y / 2 + p.radius;
      if (p.position.y > size.y - p.radius) p.position.y = size.y - p.radius;
    }
  }

  void _checkGoal() {
    double goalXMin = size.x / 2 - size.x * 0.2;
    double goalXMax = size.x / 2 + size.x * 0.2;
    
    if (ball.position.y - ball.radius < 50 && ball.position.x > goalXMin && ball.position.x < goalXMax) {
      _scoreGoal(true);
    } else if (ball.position.y + ball.radius > size.y - 50 && ball.position.x > goalXMin && ball.position.x < goalXMax) {
      _scoreGoal(false);
    }
  }

  void _scoreGoal(bool userScored) {
    if (userScored) {
      userScore++;
      spawnEmoji('😭', isUser: false); // Bot cries
    } else {
      botScore++;
      spawnEmoji('😎', isUser: false); // Bot is cool
    }
    scoreText.text = '$userScore - $botScore';
    
    if (userScore >= 3 || botScore >= 3) {
      winnerMessage = userScore >= 3 ? '$userPlayerName WINS!' : '$botPlayerName WINS!';
      overlays.add('GameOver');
    } else {
      isGoalPaused = true;
      goalPauseTimer = 0;
      overlays.add('GoalOverlay');
    }
  }

  void spawnEmoji(String emoji, {bool isUser = true}) {
    PlayerComponent target = isUser ? userPlayer : bot;
    add(EmojiBubble(emoji: emoji, startPos: target.position.clone() - Vector2(0, target.radius + 10)));
  }

  void _resetPositions() {
    ball.position = size / 2;
    ball.velocity = Vector2.zero();
    userPlayer.position = Vector2(size.x / 2, size.y * 0.75);
    bot.position = Vector2(size.x / 2, size.y * 0.25);
  }
}

abstract class PlayerComponent extends SpriteComponent {
  final String playerName;
  final double speed = 200.0;
  double get radius => size.x / 2;

  PlayerComponent({required this.playerName, Sprite? sprite, required Vector2 startPosition})
      : super(sprite: sprite, size: Vector2(60, 60), position: startPosition, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox());
    if (sprite == null) {
      // Fallback if image omitted
      add(CircleComponent(radius: 30, paint: Paint()..color = Colors.amber, anchor: Anchor.center, position: Vector2(30, 30)));
    }
    
    final textStyle = const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, backgroundColor: Colors.black45);
    add(TextComponent(text: playerName, textRenderer: TextPaint(style: textStyle), anchor: Anchor.center, position: Vector2(size.x/2, size.y + 15)));
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromLTWH(0, 0, size.x, size.y)));
    super.render(canvas);
    canvas.restore();
  }
}

class Player extends PlayerComponent {
  Player({required super.playerName, super.sprite, required super.startPosition});
}

class BotPlayer extends PlayerComponent {
  final Ball ball;
  BotPlayer({required super.playerName, super.sprite, required super.startPosition, required this.ball});

  final double botSpeed = 160.0;

  @override
  void update(double dt) {
    super.update(dt);
    
    final game = findGame() as FootballGame;
    if (game.overlays.isActive('GameOver') || game.isGoalPaused) return;

    if (ball.position.y < game.size.y / 2) {
      // Attack
      Vector2 dir = (ball.position - position);
      if (dir.length > 5) {
        dir = dir.normalized();
        position.add(dir * botSpeed * dt);
      }
      if (position.distanceTo(ball.position) < radius + ball.radius + 15) {
        Vector2 targetGoal = Vector2(game.size.x / 2, game.size.y);
        ball.velocity += (targetGoal - position).normalized() * 900;
      }
    } else {
      // Defend
      Vector2 defPos = Vector2(game.size.x / 2, game.size.y * 0.25);
      defPos.x = ball.position.x.clamp(game.size.x/2 - 100, game.size.x/2 + 100);

      Vector2 dir = (defPos - position);
      if (dir.length > 10) {
        position.add(dir.normalized() * botSpeed * dt);
      }
    }
  }
}

class Ball extends SpriteComponent {
  Vector2 velocity = Vector2.zero();
  final double friction = 0.98;
  double get radius => size.x / 2;

  Ball({required Vector2 position, Sprite? ballSprite}) 
      : super(sprite: ballSprite, size: Vector2(30, 30), position: position, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox());
    if (sprite == null) {
      add(CircleComponent(radius: 15, paint: Paint()..color = Colors.white, anchor: Anchor.center, position: Vector2(15, 15)));
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromLTWH(0, 0, size.x, size.y)));
    super.render(canvas);
    canvas.restore();
  }

  @override
  void update(double dt) {
    super.update(dt);
    final game = findGame() as FootballGame;

    if (game.isGoalPaused) return;

    position.add(velocity * dt);
    velocity.scale(friction);

    // Wall bounce
    if (position.x < radius) {
      position.x = radius;
      velocity.x = -velocity.x * 0.8;
    } else if (position.x > game.size.x - radius) {
      position.x = game.size.x - radius;
      velocity.x = -velocity.x * 0.8;
    }

    if (position.y < radius) {
      position.y = radius;
      velocity.y = -velocity.y * 0.8;
    } else if (position.y > game.size.y - radius) {
      position.y = game.size.y - radius;
      velocity.y = -velocity.y * 0.8;
    }

    _resolveCollision(game.userPlayer);
    _resolveCollision(game.bot);
  }

  void _resolveCollision(PlayerComponent player) {
    double dist = position.distanceTo(player.position);
    double minDist = radius + player.radius;

    if (dist < minDist) {
      double pen = minDist - dist;
      Vector2 normal = (position - player.position).normalized();
      position.add(normal * pen);
      
      Vector2 relativeVel = velocity; 
      double speed = relativeVel.length;
      velocity = normal * (speed * 0.8 + 150);
    }
  }
}

class Goal extends SpriteComponent {
  final bool isTop;
  Goal({required Vector2 position, required Vector2 goalSize, required this.isTop, Sprite? sprite})
      : super(sprite: sprite, position: position, size: goalSize, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
    if (sprite == null) {
      add(RectangleComponent(size: size, paint: Paint()..color = isTop ? Colors.orange : Colors.white));
    }
  }
}

class KickButton extends PositionComponent with TapCallbacks {
  final VoidCallback onKick;
  final EdgeInsets margin;
  
  KickButton({required this.onKick, required this.margin});

  late CircleComponent bg;
  late TextComponent text;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    size = Vector2(80, 80);
    anchor = Anchor.center;

    bg = CircleComponent(
      radius: 40,
      paint: Paint()..color = Colors.red.withAlpha(150),
    );
    add(bg);

    text = TextComponent(
      text: 'KICK',
      textRenderer: TextPaint(style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
      anchor: Anchor.center,
      position: Vector2(40, 40),
    );
    add(text);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    position = Vector2(size.x - margin.right - 40, size.y - margin.bottom - 40);
  }

  @override
  void onTapDown(TapDownEvent event) {
    bg.paint.color = Colors.red.withAlpha(255);
    onKick();
  }

  @override
  void onTapUp(TapUpEvent event) {
    bg.paint.color = Colors.red.withAlpha(150);
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    bg.paint.color = Colors.red.withAlpha(150);
  }
}

class EmojiBubble extends TextComponent {
  double lifeTimer = 0;
  
  EmojiBubble({required String emoji, required Vector2 startPos})
      : super(
          text: emoji,
          position: startPos,
          anchor: Anchor.center,
          textRenderer: TextPaint(style: const TextStyle(fontSize: 40)),
        );

  @override
  void update(double dt) {
    super.update(dt);
    position.y -= 50 * dt; // Float upwards
    lifeTimer += dt;
    if (lifeTimer > 1.5) {
      removeFromParent();
    }
  }
}
