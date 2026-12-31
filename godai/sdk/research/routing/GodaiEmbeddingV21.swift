import Foundation

/// One private conversation. V21 uses the unchanged V5 vector space.
public final class GodaiEmbeddingV21: @unchecked Sendable {
    public final class Request: Sendable {
        public let work: GodaiDialogue.Work
        public let topic: String
        public let reference: GodaiContext.Reference?
        public let vector: [Double]?
        public let resolvedByContext: Bool
        public let depth: Int
        fileprivate let carried: (Int,Int)?
        fileprivate init(_ work: GodaiDialogue.Work, _ topic: String, _ reference: GodaiContext.Reference?,
                         _ vector: [Double]?, _ depth: Int, _ contextual: Bool, _ carried: (Int,Int)?) {
            self.carried = carried
            self.resolvedByContext = contextual
            self.work = work
            self.topic = topic
            self.reference = reference
            self.vector = vector
            self.depth = depth
        }
    }
    public enum Reason: String, Sendable {
        case missing, ambiguous, mismatch, limit, uncertain
        public func prompt(_ language: GodaiClarifier.Language) -> String {
            switch self {
            case .uncertain: return language == .de ? "Kannst du das Thema mit einem Beispiel präzisieren?" : "Could you clarify the topic with an example?"
            case .missing: return language == .de ? "Worauf bezieht sich deine Frage?" : "What are you referring to?"
            case .ambiguous: return language == .de ? "Welches Thema möchtest du zuerst besprechen?" : "Which topic would you like to discuss first?"
            case .mismatch: return language == .de ? "Wie hängt das mit dem bisherigen Thema zusammen?" : "How does that relate to the current topic?"
            case .limit: return language == .de ? "Kannst du dein Anliegen noch einmal mit dem Thema formulieren?" : "Could you restate your question and include the topic?"
            }
        }
    }
    public enum Result: Sendable {
        case ready(Request), step(GodaiTopics.Step), needsContext(Reason)
    }
    private struct Frame {
        let reference: GodaiContext.Reference
        let vector: [Double]
        let depth: Int
        let aspect: Int?
        let role: Int?
        let agreement: Int
    }
    private let lock = NSLock()
    private let topics = GodaiTopics()
    private var frames: [String: Frame] = [:]
    private var profiles: [String: [Double]] = [:]
    private var pending: Request?
    public init() {}

    public var current: String? { topics.current }
    public var names: [String] { topics.names }

    public func setEmbeddedProfile(_ name: String, description: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard name.utf8.count <= 48, let vector = GodaiLocalEmbedding.encode(description),
              topics.setProfile(name, space: GodaiLocalEmbedding.space, vector: vector) else { return false }
        let key = name.lowercased()
        recentKey = nil
        profiles[key] = vector
        frames[key] = nil
        if let item = pending, item.topic.lowercased() == key {
            _ = topics.cancel(item.work)
            pending = nil
        }
        return true
    }


    private static let continuation = try! NSRegularExpression(pattern: "^(und |and |also |so |bitte |please )?((womit|wie|wo) (fange|beginne) ich (dabei|damit)( am besten)? an|(wie|wo) (soll|kann|könnte) ich (damit|dabei) (anfangen|beginnen|weitermachen)|was (käme|kommt|folgt|passiert) (im anschluss daran|danach|als nächstes)( damit)?|(wie|woran) (würde|könnte|kann) ich (das|es)( rechtzeitig| frühzeitig)? (erkennen|merken|vermeiden|prüfen)|was (kann|könnte|würde) (dabei|da|dann) (schiefgehen|passieren|helfen)|(kannst|könntest) du( mir)? (das|es)( bitte)?( an einem beispiel| genauer| nochmal| einfacher)? (zeigen|erklären|beschreiben)|(geht|ginge|klappt|funktioniert) das( auch)?( mit weniger aufwand| einfacher| schneller| anders| ohne hilfe)|(where|how) (would|should|could|can|do) i (begin|start|continue) with (that|it|this)|where (do|should|can|would) i go from (there|here)|(what|which step) (might|could|can|would) (go wrong|happen|come next) with (it|that|this)|how (would|could|can|do|should) i (spot|recognize|check|avoid|prevent|fix|change) (that|it|this)( in time| early| sooner)?|(could|can|would) you (walk me through|explain|show me|clarify) (that|it|this)( part| again| in detail| more simply)?|(could|can|would|should) i do (it|that|this)( with less effort| faster| differently| another way)( too)?)( genau| ungefähr| eigentlich| please| exactly| roughly)?$")
    private static let excluded = Set("refund return receipt umtausch reklamieren zurückgeben versand exchange donate tauschen umtauschen reklamation spenden lost verlorenen lostproperty oder or versus erfunden invented".split(separator: " ").map(String.init))
    private static func groups(_ raw: String) -> [Set<String>] {
        raw.split(separator: ",").map { Set($0.split(separator: " ").map(String.init)) }
    }
    private static let otherSenses = groups("train puppy,train dog,train parrot,train model,train neural,zug luft,zug luftzug,zug zigarette,zug wind,zug gesicht,zug kamin,zug schornstein,zug luftstrom,casting metal,casting fishing,casting spell,casting spells,casting aluminum,casting bronze,casting iron,casting resin,chess metaphor,bread money,light traffic,wort bedeutet,word mean,wort bedeutung")
    private struct Domain {
        let vector: [Double]
        let strong, weak: Set<String>
        let pairs: [Set<String>]
    }
    private static let domains: [Domain] = """
Garten Pflanzen|compost gardening garten gießwasser gärtnern pflanzen pflanzenerde repotting seedlings stauden sämlinge umtopfen|blätter erde feucht frost pot roots schattig shade shallow soil topf watering wilted wurzeln|
Zug Bahnhof|bahnfahrkarte bahnhof bahnsteig bahnsteige commuter fahrkarte gleiswechsel hauptbahnhof intercity nachtzug railcard railway regionalbahn zugfahrt|cancelled carriage departure einstieg gleis replacement reservation seat service sitzplatz station steige ticket train umsteigen verspätung zug|night train,train aboard,train bike,train board,train carriage,train delay,train departure,train platform,train ride,train station,train ticket,zug abfahrt,zug abfährt,zug ankunft,zug bahnhof,zug bahnsteig,zug einsteigen,zug fährt,zug gleis,zug hält,zug reservierung,zug ticket,zug umsteigen,zug verspätung
Studium Prüfung|coursework exams klausur klausuren lectures lernstoff prüfung prüfungen prüfungsvorbereitung semester studiengang studying vorlesung|blackout exam grades lecture lernen notes practice professor recall review stoff|blackout professor,lecture notes
Klavier Musik|akkorde arpeggio arpeggios chords fingersatz klavier klaviertasten metronome music musik notenlesen oktaven piano tonleiter trill|finger handgelenk keys melody pedal play scales spielen tasten tempo wrist|play chords,practice scales
Figuren Dialoge|dialoge dialogue drehbuch drehbuchautor drehbücher screenplay scriptwriting subtext|angst antagonist character handlung hauptfigur motive plot protagonist reveal satz scene villain|protagonist act,protagonist plot
Objektiv Blende|aperture brennweite camera exposures kamera kameras lens objektiv objektive schärfentiefe shutter|blende distortion edge faces focus frame hintergrund schärfe stretched unscharf zoom|camera focus,lens focus
Film schneiden|bildschnitt cutaway filmschnitt schnittprogramm schnittsoftware timeline videoschnitt videospuren überblendung|clips cut editing film footage pacing reaction schneide schnitte shot transition trim|audio timeline,audio trimming,clip sync,clips sync,schneide film,tonspur zeitleiste
Teig kneten|backen bread brot dough hefeteig proofing teig yeast|aufgehen backofen bake cracking crust flour fällt hefe kruste oven rise|
Teleskop Planeten|astronomy jupiter mond mondfinsternis planeten saturn sternbilder sternwarte telescope teleskop|flackert horizon kreist moon orbit planet punkt red rings stars sterne|moons binoculars,planet orbit
Fahrrad Kette|bicycle bike cycling derailleur fahrrad fahrradkette fahrradreifen pedale ritzel schaltung|berg brakes chain gang kette pedal rear saddle springt treten uphill wheel|chain cog,chain gears,chain shifting
Wellen Gezeiten|ebbe flut gezeiten küstenlinie meer ocean sandbank sandstreifen seashore strandlinie tides|beach currents pier shore strand tide underwater verschwindet vollmond waves wellen|beach tide,pier underwater
Keramik Vase|ceramic clay glasiere glasieren keramik kiln pottery töpfern töpferscheibe|bowl firing glaze potter rand reißt rim ton trocknen vase wheel wobbling|
Mikrofon Aufnahme|brummen kopfhörer microphone mikrofon mikrofone nachhall sprachaufnahme tonspur|audio hear hiss höre leisen noise passagen pop recording sound störgeräusche voice whispers|audio hiss,voice noise
Scheinwerfer Lampe|ausleuchtung backlight lichtsetzung lighting schattenwurf scheinwerfer softbox|cheek darker diffuse gesicht hart licht light nase schatten set shadow|schatten nase,shadow chin
Regen Wetter|forecast gewitter luftdruck niederschlag regen thunderstorm unwetter weather wetter wetterbericht|clouds frost nass overnight rain storm sturm wind wolken|rain clouds,storm rain
Stoff Nadel|jeansstoff nadel nähen nähmaschine saum sew sewing stitches|fabric faden hem naht needle stich stitch stoff thread underneath|
Regie Inszenierung|darsteller directing director inszenieren regie rehearsal|actors bewegen natürlicher performance quieter scene schauspieler stage szene take|
Rolle besetzen|audition auditions besetze callback casting nebenrolle vorsprechen|actor auswahl cast einladen lead role rolle runde tape twins|
Drehort Motivsuche|drehgenehmigung drehkulisse drehort drehorte locations motivsuche scouting|aufnahmen building crew erlaubt factory filming genehmigung inside owner schwimmbad scout verlassenen|rent shoot,shoot courtyard
Drehplan Drehtag|callsheet disposition drehplan drehtag scheduling|day einstellungen mittagspause schaffen schedule shooting szenen take tonight wrap|
Kostüm Garderobe|costume costumes garderobe kostüm kostüme wardrobe|continuity hauptfigur hero jacket kleidung mantel outfit schmutzig spare szene|
Animation Bewegung|animate animation animieren animiert animierte inbetweens keyframe keyframes|ball bewegung bouncing cycle frames hüpfende jump landen steif walk|character frames,figur bewegung,figur blinzeln
Effekte Simulation|chromakey composited compositing effekte greenscreen trackingpunkte vfx|debris effects erase grüne haaren leuchten post rauch simulate simulation simuliere wires|green fringe,simulation funken
Verleih Kino|cinemas distributors filmverleih kinostart programmkinos theatrical verleih|book bringen distribution feature film kino premiere release streifen theaters|
Quellcode Programmierung|coding compiler debug debugger ide programmers programmieren programmierung programming quellcode quelltext|argument code crash funktion leeren liste loop program schleife stürzt|fehler schleife,program running,running code
Schrift Farbpalette|farbpalette fonts layout schrift schriftart schriftarten typografie typography whitespace überschrift|brand design farbe font lesbar logo plakat poster spacing|font spacing
Kochen Zutaten|cook cooking kochen kochtopf kürbissuppe lentils onions soße zutaten|ingredients pan pfanne retten sauce servieren soup sticking suppe versalzene|binde suppe,würze suppe
Laufen Kondition|jogging kondition laufschuhe lauftraining läufer marathon runners strides|faster finish kilometer langsamer laufen letzten pace race run running|running pace,running shoes,running track
Wandern Berge|gipfelkreuz hiking summit trails wanderung wanderwege|aufstieg berge boots climb gipfel hütte ridge rocky trail|
Sprache Grammatik|grammar grammatik konjugieren nebensatz spanish tenses verben vokabeln|conversation language past perfect perfekt satz sprache tense verb|verb tense
Holz Werkbank|hobel holzbrett lumber sawdust sperrholz tischlerei werkbank woodworking|boards brett gesägten grain holz oak plane sand splitter staining sägen|holz sägen
Schach Schachbrett|checkmate chess knight rochieren rooks schach schachbrett schachfigur schachgebot schachspiel schachzug schachzüge schachzügen|board brett figuren fork king könig pawn queen springer|zug bauern,zug dame,zug könig,zug matt,zug schach,zug schachbrett,zug springer
""".split(separator: "\n").map { line in
        let f = line.components(separatedBy: "|")
        return Domain(vector: GodaiLocalEmbedding.encode(f[0])!,
                      strong: Set(f[1].components(separatedBy: " ")),
                      weak: Set(f[2].components(separatedBy: " ")), pairs: groups(f[3]))
    }

    private struct Evidence {
        let vector: [Double]?
        let conflict: Bool
        init(_ value: [Double]? = nil, conflict: Bool = false) {
            vector = value
            self.conflict = conflict
        }
    }

    // Integer word and subword log-lift weights. Row 32 represents rejection.
    private static let learned: [String: [(Int,Int)]] = {
        var table: [String: [(Int,Int)]] = [:]
        let chunks = ["""

aachen 1:37
abandoned 18:75
abend 14:37
abendessen 26:37
abfahrt 1:104
abfahrtszeit 1:37
abgetragen 10:37
abkühlen 11:37
ablauf 19:37
about 4:37
abroad 23:104
abschleifen 30:104
abschmecken 26:37
abstand 8:37
abstieg 28:37
absturz 24:75
abstände 25:75
abstürzen 24:37
abteil 1:37
abwechslung 3:37
accent 29:37
access 18:75
accessibility 25:37
accessible 18:37
accessoires 20:37
accessories 20:37
accessory 20:37
acoustics 12:37
across 8:37
act 4:37
acting 16:104
action 25:104
actor 17:100 20:69
actors 16:104
actress 17:37
add 20:34 22:73
adding 6:34 26:73
adjective 29:75
adjektiv 29:37
adjust 5:71
affect 10:34
afternoon 10:36 19:36
again 7:34 10:34 27:34
against 9:37
agency 17:37
agentur 17:75
ahead 1:36 23:36
aisle 1:37
akkorde 3:104
akkorden 3:37
akt 4:71 20:71
aktuelle 1:37
aktuellen 19:37
akzent 29:75
algen 10:37
algorithm 24:37
algorithmus 24:37
alignment 25:37
alike 29:37
all 5:34 10:73
alle 19:37
alles 2:37
allow 19:37
allowed 18:36 31:36
along 10:34 15:73
alpen 28:75
alpine 28:37
als 8:36 18:36
alten 18:36 30:36
alternate 27:37
ambience 12:37
ambient 13:37
andere 8:68 31:68
anderen 1:36
anders 29:37
anfang 6:37
anfangssequenz 6:37
anfänger 27:37
angaben 17:37
anger 16:37
animate 21:104
animated 21:37
animation 21:151 32:7
animator 21:37
animieren 21:75
animierte 21:75
ankunft 1:75
ankündigen 23:37
anleiten 16:37
another 8:34 31:34
anprobe 20:104
ans 0:37
anschluss 1:104
anschlusszug 1:37
ansicht 25:37
anstieg 28:75
anstrengend 28:37
antagonist 4:37
anweisung 16:37
anweisungen 16:75
anwendung 24:126
anyone 0:37
anziehen 20:75
anzug 20:104
aperture 5:104
app 24:104
appears 21:37
applicant 17:75
application 24:75
applying 30:37
approach 23:37
approve 18:37
arc 4:37
are 5:71 8:33 10:33
argument 16:37
around 19:30 22:30 25:30 28:30
arpeggios 3:75
arrange 3:36 23:36
arrays 24:37
arrival 1:73 19:34
arrives 19:37
article 29:37
artikel 29:37
ascent 28:37
asteroid 8:75
asteroiden 8:37
astronomie 8:37
astronomy 8:37
atem 27:75
atemlos 27:37
attach 11:73 30:34
attack 31:37
attend 17:37
auch 1:36 23:36
audience 4:33 23:102
audio 6:66 12:96
audition 17:172
auditioning 17:37
auditions 17:37
aufgaben 2:37
aufgehen 7:37
aufgeht 7:36 15:36
aufhellen 13:37
aufheller 13:37
aufhängen 24:37
aufhängt 24:37
aufklaren 14:37
aufnahme 12:104
aufnahmen 5:36 18:36
aufnehmen 12:37
aufstieg 28:126
auftritt 16:37
aufwärmen 27:37
augen 16:37
august 8:37
ausdauer 27:75
ausdruck 16:36
ausfransen 15:37
ausgefranste 15:37
ausgeleuchtet 13:75
ausland 23:126
ausleuchten 13:75
ausrichtung 25:37
ausrisse 30:37
ausrüstung 28:37
aussaat 0:37
aussicht 28:37
aussichtspunkt 28:37
aussprache 29:126
auswahl 17:104
auswendig 2:37
auswendiglernen 2:37
auswertung 23:37
auswählen 17:37
autofocus 5:37
automated 24:37
außenaufnahmen 19:37
außendreh 18:75
außer 27:37
availability 19:37
avoid 13:37
away 10:73 30:34
back 27:37
backblech 7:37
backdrop 18:37
backdrops 22:37
backen 7:126
backform 7:37
background 5:68 12:68 17:30 22:30
backgroundnoise 12:37
backlight 13:37
backofen 7:37
backpack 28:37
backpulver 7:37
backstory 4:37
backup 20:37
backzeit 7:37
bahn 1:73
bahnfahrt 1:37
bahnhof 1:32 18:32
bahnsteig 1:75
bake 7:37
baked 7:37
baking 7:69
balance 32:3
balcony 0:75
balken 30:37
balkon 0:75
ball 21:144
bank 32:19
barrierefreiheit 25:37
bass 3:75
batter 7:75
baue 22:36
bauer 31:37
bauern 31:75
baumwolle 15:37
beach 10:104
beam 30:75
beantrage 18:37
beat 3:37
beats 3:37
bedeutung 29:36
bedienung 25:75
bedrohtes 31:37
beete 0:37
befestige 15:37
befestigen 11:37
begin 23:37
beginnen 4:36 27:36
beginner 27:37
behalte 2:37
behalten 2:37
behebe 24:37
beheben 24:37
behind 3:36 5:36
beiden 16:37
beizen 30:37
bekomme 6:61 11:26 13:26 16:26 22:26 26:26 30:61
bekommen 23:36
bekommt 11:33 21:102
belastung 9:37
beleuchten 13:37
beleuchtung 13:73
belichtung 5:36
believable 4:36 21:36
benutzerfreundlich 25:37
benutzeroberfläche 25:37
beobachte 8:37
beobachten 8:36
bereite 26:37
berg 28:37
berge 28:37
bergen 28:75
bergtour 28:37
beschichtung 11:37
beschleunigung 21:37
besetzen 17:75
besetzung 17:37
besetzungsliste 17:37
besichtigung 18:37
besser 2:36 29:36
bessere 16:37
best 6:30 15:68
besten 8:34 15:34 20:34
besucher 25:37
between 6:111 12:58 17:23 21:58 25:23 29:23
beweggrund 4:37
beweggründe 4:37
bewegt 5:36 21:36
bewegte 5:37
bewegung 21:75
bewegungen 21:37
bewegungsablauf 21:75
bewegungsabläufe 21:37
bewegungspfad 21:37
bewegungsphasen 21:37
bewerben 17:37
bewerbern 17:37
bewerbung 17:126
bewerbungen 17:37
bewässern 0:37
bewölkt 14:37
bicycle 9:69
bigger 0:37
bike 9:96 32:12
bild 22:126
bildausschnitt 5:37
bilder 5:75
bildern 5:37
bildfolge 21:37
bildmontage 22:37
bildrauschen 5:37
bildschirm 25:75
bildschirmen 25:37
bildschnitt 6:37
bin 27:37
binde 26:37
binoculars 8:37
bis 2:71 4:33 28:33
bishop 31:104
bisque 11:37
blackout 2:37
blank 2:75
blechern 12:75
bleibt 3:33 7:71 14:33
blende 5:73 6:34
blendeffekt 6:37
blendung 13:37
blick 16:37
blinzeln 21:75
blitz 14:37
blockieren 19:37
bloom 0:37
blumen 0:37
blumentopf 0:75
blur 5:37
blurrier 5:37
blurry 5:104
blätter 0:144
blüte 0:37
blüten 0:37
board 30:73
boardgame 31:37
boarding 1:37
boards 30:37
boden 30:37
bodies 8:37
body 8:37
bohrer 30:37
book 1:36 23:36
booked 1:75
booking 19:37
boots 28:126
bounce 21:75
bouncing 21:104
bowl 11:104
bowls 11:37
boxoffice 23:37
brake 9:37
brakes 9:37
braking 9:37
brandung 10:75
braten 26:37
brauche 15:27 18:63 21:27 28:27 30:27
brauchen 14:34 18:34
braucht 3:33 4:71
braun 0:37
bread 7:34
break 27:75
breaks 19:104
breath 27:104
bremen 1:37
bremse 9:75
bremsen 9:75
brennen 11:75
brennofen 11:104
brennweite 5:75
brett 30:75
bretter 30:75
brettspiel 31:37
bricht 15:37
bright 13:75
brightness 13:75
brillengläsern 13:37
bring 14:96 32:12
bringe 16:73 23:34
bringen 23:37
bringt 14:37
brot 7:104
brother 17:37
brown 7:37
brummen 12:126
brötchen 7:75
bubble 11:37
bubbles 11:37
buch 2:37
bug 24:37
bugs 24:104
build 4:36 27:36
building 18:75
but 29:37
butter 7:75
button 24:34 25:73
buttons 25:37
buyers 23:37
buzzing 12:75
bösewicht 4:37
bügeln 15:37
bühne 16:37
bündchen 15:37
cabin 28:75
cake 7:104
calendar 19:104
call 17:36 19:36
callback 17:37
callsheet 19:37
calltime 19:75
camera 5:66 32:28
cancel 1:37
candidate 17:37
candidates 17:37
capture 31:126
carpenter 30:37
carpentry 30:37
carriage 1:37
cartoon 21:75
cast 17:37
casting 17:158 32:41
castling 31:37
catch 1:73 2:34
catchy 3:37
causes 22:37
celestial 8:37
center 7:37
ceramic 11:37
ceramics 11:37
cgi 22:37
chain 9:160
chair 30:144
chance 14:37
change 1:29 14:29 16:29 19:29 29:29
changing 5:73 9:34
character 4:71 20:33 21:33
characters 4:37
checkmate 31:75
chess 31:69
chessboard 31:37
chessmen 31:37
chesspiece 31:75
child 17:37
chin 13:37
choose 17:34 20:34 27:34
chord 3:37
chords 3:75
chorus 3:126
cinema 23:75
cinemas 23:37
class 32:3
classes 24:37
classroom 2:37
clay 11:126
clear 14:104
clearer 4:37
click 24:75
climb 28:126
climbs 9:37
clip 6:75
clipping 12:37
clips 6:144
close 24:75
closeup 5:37
closing 18:37
clothes 20:75
clothing 20:75
clouds 14:37
cloudy 14:73 22:34
cluttered 25:37
coach 1:37
coast 10:73
coastal 10:37
coastline 10:37
coat 14:33 20:102
coax 16:75
code 24:104
coding 24:34
cog 9:37
collapse 7:75
collapses 11:37
collapsing 11:37
college 2:37
combine 32:32
come 9:37
comes 15:37
comet 8:37
coming 15:37
commute 1:37
commuters 1:37
compass 28:37
competition 27:37
compile 24:37
compiler 24:126
compose 3:37
composited 22:75
compositing 22:126
compost 0:37
compression 12:37
conflict 4:37
conjugate 29:75
conjugation 29:37
connecting 1:37
connection 1:104
consecutive 6:37
constellation 8:37
container 0:37
continuity 20:37
continuous 21:37
contrast 13:36 25:36
control 21:37
convincing 4:30 16:30 17:122
cook 26:126
cookies 7:37
cooking 26:34
coral 10:75
correct 29:37
cosmos 8:37
costume 20:100
costumes 20:37
cotton 15:37
could 1:26 4:90 8:26 16:26 23:26
coursework 2:75
courtyard 18:75
cracking 11:75
crackle 12:75
cracks 11:75
cram 2:37
cramming 2:37
crash 24:126
crew 19:160
crockery 11:37
crossfade 6:37
crumb 7:37
crust 7:104
cuff 15:37
cups 11:37
curl 0:37
curly 22:37
current 10:37
currents 10:75
curry 26:37
curves 21:37
custom 22:37
customary 17:37
cut 6:36 30:36
cutaway 6:37
cuts 6:75
cycle 21:75
cycleway 9:37
cycling 9:73
damage 10:37
dame 31:104
darf 7:27 11:63 18:27 31:136
dark 13:37
darkness 5:37
darsteller 16:124 20:32
darstellerinnen 17:37
darstellern 16:37
darstellung 16:37
dass 6:34 15:34 24:34
date 19:37
datenstruktur 24:37
dates 19:37
dauer 19:37
day 19:75
daylight 13:37
days 19:75
dazu 16:75
deadline 19:37
deadlines 19:75
debug 24:75
debuggen 24:37
debugging 24:104
dehnbarem 15:37
deklination 29:37
delay 1:75
delayed 1:73 19:34
delays 1:37
delivery 16:104
demoband 17:75
demonstrate 16:37
denim 15:104
dense 7:75
depart 1:37
departure 1:75
departures 1:37
depth 5:37
depthmap 22:37
derailleur 9:37
des 4:33 8:33 10:33 18:33
descent 28:75
design 25:73
despite 7:37
detective 17:73 20:34
deute 4:37
deutsch 29:37
developer 24:37
dialect 29:37
dialekt 29:37
dialog 4:104
dialoge 4:34
dialogue 4:36
dick 11:37
dicke 14:37
dickes 30:37
did 7:37
diese 3:37
diesem 5:33 12:33 15:33
diesen 3:37
dieser 24:37
dieses 29:37
""",
"""
difference 29:37
different 1:30 3:30 12:30 25:30 29:68
diffuser 13:75
diffusor 13:37
digital 22:104
digitalen 22:37
digitally 22:75
dim 13:37
dingen 29:37
dinner 26:144
direct 0:36 16:36
directing 16:37
director 16:140
direkt 24:37
disappear 22:37
disappears 10:37
discover 4:37
dish 26:75
disposition 19:37
dissolve 6:37
distance 27:104
distances 27:37
distant 8:37
distortion 12:37
distribution 23:37
distributor 23:75
donner 14:37
doppelte 13:37
dots 8:37
dough 7:104
dowels 30:75
down 21:37
downhill 9:75
drainage 0:37
dramatic 4:37
dramatisch 4:37
dramaturgie 4:37
drawing 2:37
dreh 19:36 22:36
dreharbeiten 19:37
drehbeginn 19:75
drehbuch 4:118 32:10
drehbuchs 4:37
drehen 18:124
drehgenehmigung 18:126
drehgenehmigungen 18:37
drehkulisse 18:37
drehort 18:140
drehorte 18:37
drehplan 19:118 32:10
drehplatz 18:75
drehscheibe 11:37
drehschluss 19:37
drehtag 19:142
drehtage 19:37
drehvorbereitung 19:37
drehwoche 19:37
drehzeit 19:37
dress 20:36
dressing 20:37
dried 11:37
drift 6:37
drill 30:75
driveway 18:37
drizzle 14:37
droop 0:37
drooping 0:37
drums 3:75
dry 11:37
drying 11:75
drücken 25:37
dumpfe 12:37
dumpfen 12:37
dunes 10:37
dunkel 13:37
dunklen 13:37
duplicates 20:37
duration 19:37
durch 8:34 16:34 27:34
durchhalten 27:75
during 2:68 12:30 16:98
dämpfe 12:37
dübel 30:37
dünen 10:37
düngen 0:37
dünger 0:37
dünn 26:37
dünne 26:37
dünsten 26:37
dürfen 0:34 18:73
each 16:36 21:36
earlier 19:37
early 0:36 4:36
earth 8:37
earthenware 11:37
easier 25:75
easily 29:37
easing 21:37
easy 3:34 25:73
ebbe 10:104
ebenem 30:37
echo 12:75
edge 8:34 15:73
edges 5:34 15:73
editing 6:37
editor 6:37
effects 22:75
effekte 22:37
effekten 22:37
eggs 7:37
eier 7:37
eiert 9:37
eigenen 12:37
eigentümers 18:37
eignen 0:37
eignet 0:34 30:34
einbauen 27:37
einer 4:33 24:33
einfach 7:36 18:36
einfache 25:37
eingefallen 7:37
eingängig 3:37
eingängige 3:37
eingängiger 3:37
einholen 18:37
einladen 17:37
einladung 17:37
einnähen 15:75
einpacken 14:37
einplanen 19:37
einprägen 2:75
einreichung 23:37
einseitig 13:37
einstellungen 6:104
eintopf 26:37
einzahl 29:37
einzelbilder 21:37
elastisch 15:37
elastischen 15:37
elevation 28:37
emotion 16:75
emotional 16:37
emotionen 16:37
empfang 20:37
empty 18:75
encourage 16:37
ende 4:34 6:34 29:34
endgame 31:37
ending 4:102 29:33
endings 29:37
endlich 27:37
ends 15:37
endspiel 31:37
endung 29:75
endurance 27:104
engere 17:37
englisch 29:102
english 29:75
ensemble 16:104
entferne 22:37
entfernen 6:71 22:33 30:33
entfernung 8:37
entrance 16:37
entwickler 24:37
entwicklung 4:37
equalizer 12:75
equally 17:37
erase 22:37
erde 0:102 8:33
erkenne 7:32 8:100 24:32
erklärungen 4:37
erlaubnis 18:37
ernten 0:37
erreiche 23:37
erreichen 1:36 23:36
error 24:37
errors 24:37
erscheinen 19:37
erscheint 8:37
ersetzen 22:37
erstelle 2:36 22:36
ersten 4:34 6:34 27:34
erzähle 4:37
erzählen 4:75
erzähler 4:37
erzählung 4:37
eröffnung 31:75
escape 8:37
essen 26:75
etwas 24:37
even 27:37
evening 2:36 14:36
evenly 13:75
ever 8:37
every 10:36 17:36
everyone 17:36 19:36
everything 2:36 24:36
exactly 3:37
exam 2:126
exams 2:104
exception 24:37
explosion 22:126
exposure 5:75
express 1:104
expression 16:75
expressions 16:37
exterior 18:104
extra 19:104
extras 17:37
eyes 13:37
fabric 15:126
fabrik 18:37
face 13:75
faces 5:37
facial 16:75
factory 18:104
facts 2:37
fade 6:37
faden 15:104
fahrgast 1:37
fahrkarte 1:37
fahrkarten 1:37
fahrplan 1:37
fahrrad 9:138
fahrradhelm 9:37
fahrradreifen 9:37
faint 12:37
fake 22:37
fall 29:37
fallen 0:36 7:36
falls 10:37
falsche 3:36 5:36
far 1:34 10:34 23:34
farbpalette 25:37
farbtemperatur 13:75
fare 1:37
farther 10:75
fashion 20:37
fast 5:37
fastener 15:37
faster 3:37
faulen 0:37
federnden 21:37
feel 16:73 21:34
feels 21:37
fehlen 0:37
fehler 24:160
fehlt 1:37
feine 15:37
feinschnitt 6:37
feld 31:75
felder 31:37
felge 9:37
fenster 0:34 24:34
fensterplatz 1:37
fern 0:37
fertigen 23:75
fertiger 23:37
fertilizer 0:37
fest 20:37
festival 23:126
festlichen 20:37
feucht 7:37
feuchtigkeit 0:37
few 6:37
figur 4:30 20:30 21:98 31:30
figuren 4:69 31:100
fill 13:37
film 6:29 18:29 23:140
filme 23:37
filmen 18:37
filming 18:120 22:29
filmmarkt 23:37
filmrechte 23:37
filmsequenz 6:37
filmstart 23:37
filmverleih 23:37
filmvertrieb 23:75
final 20:36 28:36
finale 4:37
finals 2:104
find 17:120 24:66 25:29
finde 1:32 23:69 24:32
finden 18:36 25:36
finish 19:36 27:36
finished 23:37
firing 11:104
first 3:28 6:28 15:28 16:28 17:28 27:64
fische 10:37
fish 10:36
fit 3:33 19:71
fitting 20:124
fix 26:36 30:36
flach 10:37
flashback 4:104
flashcards 2:126
flat 3:33 9:71 30:33
flecken 0:37
flicken 9:37
float 21:37
floods 10:37
floor 28:36 30:36
flour 7:75
flowers 0:37
fluffy 7:37
flut 10:75
flüssige 21:37
flüssiger 21:37
focal 5:37
focus 5:75
fog 14:75
fokus 5:37
foliage 0:37
follow 3:37
font 25:104
fonts 25:75
footage 6:71 22:33
footwear 20:37
force 31:75
forced 16:37
forecast 14:124
foreshadow 4:37
forgetting 2:75
formal 20:37
formen 11:37
forms 29:37
fortschritte 27:37
foto 5:75
fotografieren 5:37
fotos 5:37
frames 21:37
framing 5:37
französisch 29:37
französischen 29:37
fraying 15:75
freeze 5:34 24:73
freezes 24:37
freistellen 22:37
freistellung 22:37
freitag 2:34 14:34 19:34
french 29:73
frequency 12:37
frequenz 12:37
fringe 22:75
fristen 19:37
front 5:36 9:36
frost 14:75
frostproof 0:37
fry 26:75
früh 14:36 19:36
full 5:37
function 24:37
funkeln 8:75
funken 22:37
funktion 4:32 24:124
furniture 30:75
fäden 15:37
fährt 1:75
fällt 7:37
führt 16:34 28:73
fünf 27:37
galaxie 8:37
galaxy 8:126
gambit 31:37
gang 9:34 21:73
gangart 21:37
ganz 29:36 30:36
ganze 19:36 31:36
ganzen 2:37
gap 6:75
garden 0:71
gardening 0:34
garderobe 20:100
garlic 26:75
garment 20:37
garments 20:37
garn 15:104
garten 0:71
gear 9:37
gears 9:104
gebe 16:36
gebrannten 11:37
gebäck 7:37
gebäude 18:75
gedächtnis 2:75
geeignet 15:36 18:36
geeigneten 18:37
geformten 11:37
gefühl 16:37
gegen 13:32 31:69
gegenlicht 13:75
gegner 31:75
gegnerischen 31:37
geht 3:34 7:34 27:34
gehören 17:37
gelb 0:37
gelenke 21:37
gelenken 21:37
gelände 18:104
gemeinsam 32:3
gemüse 0:37
gemüsepfanne 26:37
genehmigung 18:75
geometrie 22:37
geometry 22:37
gepäck 28:37
geraten 26:37
gericht 26:37
german 29:75
geräusche 12:37
gesang 3:37
geschichte 4:37
geschwindigkeit 21:37
gesicht 13:126
gestalten 25:75
gestik 16:75
gesture 16:75
gestures 16:37
gesucht 17:37
get 13:32 14:32 23:69 27:32
gets 15:37
getting 14:36 27:36
gewicht 21:37
gewinne 31:75
gewitter 14:37
gewünschten 16:37
gezeichnete 21:126
gezeiten 10:73
gibt 14:36
gießen 0:75
gilt 1:36
gipfel 28:102
gitarre 3:37
give 4:75
glance 25:37
glanz 13:75
glanzstellen 13:37
glare 13:104
glasieren 11:37
glasses 13:75
glasur 11:126
glatt 30:126
glaubhaft 16:37
glaubwürdig 4:36 21:36
glaubwürdige 16:36 22:36
glaubwürdiger 16:37
glaze 11:104
glazed 11:75
glazing 11:37
gleich 29:37
gleiche 26:37
gleichmäßig 13:37
gleichmäßiger 13:37
gleichmäßiges 3:36 13:36
gleis 1:104
gloomy 3:75
glow 8:75
glue 30:75
goal 4:37
goes 2:34 7:73
grain 5:37
grainy 5:75
grammar 29:73
grammatical 29:37
grammatik 29:73
grant 18:37
grease 9:75
green 22:75
greenscreen 22:144
grid 25:37
grow 0:75
groß 8:37
große 23:37
guesses 4:37
guidance 16:37
guide 16:37
guitar 3:75
hafen 18:37
hagel 14:37
hail 14:37
hair 22:37
half 13:37
hall 12:37
halle 18:37
halte 3:36 27:36
halten 30:37
halterung 22:37
haltung 16:37
hammer 30:75
hand 3:37
handgemacht 11:37
handle 11:37
handlebars 9:75
handles 11:37
handlung 4:37
handmade 11:75
handy 25:73
handyvideo 17:75
happens 19:36
hard 7:37
harmonien 3:37
harmonize 3:37
harmony 3:37
harsh 13:37
harte 7:33 13:102
harvest 0:37
hat 4:32 32:17
hats 20:37
hauptbahnhof 1:37
hauptdarsteller 17:37
hauptfigur 4:73 20:34
hauptrolle 17:102
hausaufgaben 2:37
haut 13:37
have 4:34 28:34
head 2:37
headphones 12:144
headshot 17:126
healthy 0:37
hear 12:126
hearing 12:37
heavier 21:75
heavy 14:75
hefe 7:126
heil 11:37
held 4:75
helden 4:37
hell 13:37
helligkeit 13:37
helmet 9:36
help 12:34 24:73
hem 15:104
hemd 20:36
henkel 11:75
her 13:37
heraus 16:36 30:36
herausbringen 23:37
herbs 0:75
herd 26:37
here 29:37
hero 4:75
herunter 0:37
heute 14:73
hide 22:36
hier 18:36 29:36
high 10:37
highlights 13:75
hike 28:37
hiking 28:144
hilft 2:34 12:34
himmel 8:124 22:32
himmelskörper 8:75
hinten 9:37
hintergrund 5:73 12:34
hintergrundaustausch 22:37
hintergrundgeräusche 12:37
hinterrad 9:104
his 4:75
hiss 12:104
hobel 30:37
hochwasser 10:37
hochzeitsszene 20:75
hof 18:37
holz 30:124
holzbrett 30:37
holzbretter 30:37
holzoberfläche 30:37
home 14:36 30:36
homepage 25:104
homework 2:75
hook 3:37
hose 15:36 20:36
hotel 32:3
hours 19:37
houseplant 0:37
hum 3:73 12:34
humidity 14:37
hund 21:34
hundert 27:37
hut 20:37
hält 15:37
hängen 0:75
hängt 24:37
höchsten 10:37
höhenmeter 28:37
hören 12:75
hört 14:37
hüpfen 21:75
hütte 28:104
icons 25:37
ihn 16:37
illuminate 13:37
illumination 13:37
immediately 24:37
immer 14:37
improve 4:34 25:34 27:34
improves 25:37
improvisation 16:104
include 17:36 20:36
independent 23:37
""",
"""
indie 23:37
ineinander 6:37
information 2:37
ingredients 26:37
innen 7:37
innenraum 18:37
inneren 24:37
ins 2:36 23:36
inside 18:75
inspection 18:37
instead 13:34 26:34 30:34
instruments 3:37
inszenieren 16:37
inszenierung 16:75
intercity 1:37
interface 25:102
interior 18:37
internationales 23:37
interpolation 21:75
interval 27:37
intervall 27:37
interview 12:36
into 7:29 15:29 19:66 26:29 27:29
intro 6:37
introduce 4:37
ironing 15:37
irregular 29:104
issues 18:37
ist 5:24 7:24 12:24 15:24 28:89 32:5
jacke 20:34
jacket 14:32 20:100
jahr 2:37
jedem 9:37
jeder 12:37
jedes 5:37
jewelry 20:37
jog 27:37
joggen 27:126
jogging 27:124
join 6:33 30:102
joints 21:75
journey 1:36 4:36
jump 6:100 31:69
jumpcut 6:37
jungpflanzen 0:37
jupiter 8:75
kabel 22:75
kalender 19:37
kalt 7:36 14:36
kamera 5:68 16:68
kamerafahrt 5:37
kameratracking 22:37
kante 13:37
karte 28:37
karteikarten 2:37
katze 21:37
kaufen 1:37
kaum 7:36 12:36
keep 0:27 6:27 11:27 13:27 15:27 20:27 27:63 30:27
keeps 7:34 11:34 15:34
keimen 0:37
keine 27:37
kekse 7:37
kelp 10:37
keramik 11:144
kette 9:144
kettenöl 9:37
keyframe 21:37
keyframes 21:144
keyframing 21:37
keying 22:37
kiln 11:126
kilometer 27:160
kind 30:37
king 31:104
kino 23:104
kinos 23:75
kinosaal 23:37
kinostart 23:104
klang 12:37
klangfolge 3:37
klappert 9:37
klassen 24:37
klausur 2:126
klausuren 2:37
klavier 3:98
kleid 20:73
kleider 20:75
kleidung 20:104
kleine 3:37
kleinem 25:37
kleinen 3:34 8:34 25:34
klingen 29:37
klingt 12:73 29:34
knacken 9:36 12:36
knackt 9:37
knead 7:75
kneten 7:75
knight 31:104
knistern 12:37
knoblauch 26:75
knopf 15:75
knospen 0:37
kochen 26:75
kochzeit 26:37
kombiniere 22:73
komet 8:37
kommen 10:36 26:36
kommt 7:33 23:33
komparsen 17:37
kompass 28:37
komponieren 3:37
komponist 3:37
kompost 0:37
kondition 27:104
konflikt 4:104
konjugieren 29:37
kontrast 13:37
konzentration 2:75
koordiniert 23:37
kopf 2:73 3:34
kopfhörer 12:37
korallen 10:37
kostüm 20:71
kostümbild 20:37
kostüme 20:102
kostümprobe 20:37
kratzer 30:75
kreisen 8:37
kriege 2:34 13:34 30:34
krume 7:37
kruste 7:75
kräuter 0:73
kuchen 7:104
kulisse 18:37
kunstlicht 13:37
kurven 21:37
kurz 2:75
kurzatmig 27:37
kurzes 17:37
könig 31:172
königsflügel 31:37
körnig 5:75
körperhaltung 16:37
kümmert 23:37
kürzen 6:104
küste 10:126
küstenlinie 10:37
lackieren 30:37
lade 17:37
laden 18:37
lag 3:37
lamp 13:73
lampe 13:75
lampen 13:37
landlord 18:37
lands 21:37
lang 28:37
lange 4:29 7:66 26:29
language 29:36
lap 27:37
lasse 21:36 22:36
lassen 22:37
last 1:36 3:36
late 19:37
laufen 21:68 27:68
laufschuhe 27:37
lauftraining 27:75
laufzeit 27:37
launch 23:36 24:36
lautsprecher 12:37
lautstärke 12:37
layout 25:144
lead 16:33 17:71 20:33
learn 2:36
leave 25:37
leaves 0:75
leaving 7:36 13:36
lecture 2:75
lectures 2:37
leeds 1:37
leer 18:37
leerstehende 18:37
left 3:37
leftover 26:75
leftovers 26:126
leg 30:75
legal 31:75
legs 30:75
leichter 25:37
leinen 15:37
leinwand 23:104
leises 12:37
leiste 30:37
length 5:37
lenker 9:75
lens 5:124
lernen 2:75
lernkarten 2:75
lernplan 2:75
lernstoff 2:37
lesbar 25:75
lesbarkeit 25:37
lesen 2:37
less 3:33 7:33 16:71
lessons 2:37
let 18:37
letzte 4:37
letzten 4:37
leuchten 8:75
leuchtende 8:75
leute 17:75
level 10:37
levels 12:104
license 23:37
licensing 23:37
licht 5:68 13:68
lichtjahre 8:37
lichtpunkte 8:37
lichtquelle 13:37
lichtquellen 13:37
lichtsetzung 13:37
lieber 14:37
lied 3:75
liedtext 3:37
light 5:34 13:34 21:34
lighting 13:33 32:1
lightning 14:37
like 3:37
linen 15:37
lines 12:37
lining 15:37
linse 5:37
lit 13:37
loaf 7:144
location 18:140
locations 18:75
lock 5:37
locker 7:37
lockere 15:37
long 6:30 8:30 11:30 26:30 27:30 28:30
longer 19:36 27:36
look 5:66 16:29 20:96 21:29
looking 13:37
lookout 28:37
loop 21:104
looping 21:37
loops 24:104
loose 15:75
loosen 0:37
lose 6:37
low 5:37
lowlight 5:37
luft 9:36 27:36
luftblasen 11:37
luftfeuchtigkeit 14:37
luftpumpe 9:37
luminance 13:37
lunch 26:75
lunchtime 14:37
lyrics 3:75
längere 27:37
lässt 20:37
läufer 27:37
läuferfigur 31:37
läuferin 27:37
löse 4:37
löst 11:37
lücke 6:75
mache 3:69 7:32 13:32 25:32
macht 13:37
mahlzeit 26:37
mahlzeiten 26:37
main 4:34 25:73
maintain 27:75
makes 3:36 8:36
mal 5:37
man 6:36 18:36
manche 8:75
mantel 20:75
many 2:34 19:73
map 28:75
marathon 27:157
marine 10:37
markiere 20:37
mask 22:37
maske 22:104
match 20:37
matchmove 22:37
mate 31:75
material 22:37
matt 31:75
meal 26:37
mean 29:37
meaning 29:37
meer 10:36
meeresspiegel 10:37
meerwasser 10:37
meerwassers 10:37
meeting 16:37
mehl 7:37
mehr 16:32 21:32 23:32 24:69
mehrere 20:36 27:36
mehreren 29:37
mehrtagestour 28:37
mehrtägige 28:37
mehrzahl 29:75
meilensteine 19:37
mein 1:21 4:55 5:21 7:84 31:21 32:28
meine 0:63 11:63 12:27 24:27 27:27
meinem 8:36 9:36
meinen 1:33 5:33 31:33
meiner 0:58 1:23 3:23 11:87 15:23 24:58 27:23 30:23
meines 4:34 30:34
meldet 24:37
melodie 3:75
melodien 3:37
melody 3:75
memorise 2:37
memorization 2:37
memorize 2:37
memory 2:37
menu 25:75
menü 25:75
merke 27:37
merken 2:36 29:36
mesh 22:37
message 24:37
meteor 8:37
meteors 8:37
metern 27:75
methoden 24:37
methods 24:37
mich 18:36
microphone 12:100
middle 7:75
middlegame 31:37
mikro 12:37
mikrofon 12:122
milchstraße 8:37
mildern 26:37
mile 27:75
miles 27:75
milestones 19:37
mimik 16:75
mind 2:37
minute 21:37
minuten 1:75
mir 2:30 3:30 9:30 27:30 29:30
mischen 12:37
mischpult 12:37
miss 1:36 25:36
missed 1:73 2:34
mitnehmen 14:75
mitsingen 3:75
mitsummen 3:37
mitte 7:75
mittelspiel 31:37
mix 12:34
mixer 12:37
mobil 25:37
mobile 25:104
mobilgeräte 25:37
mockup 25:37
modeling 22:37
modellieren 11:37
modellierung 22:37
mond 8:126
monolog 4:37
monologue 4:37
montag 19:37
montage 6:37
moon 8:102
moons 8:37
more 7:32 16:69 22:32 29:32
morgen 7:33 14:71 19:33
morgenfrüh 19:37
morning 10:36 14:36
motion 21:104
motiv 3:34 5:34 18:34
motive 4:73 5:34
motives 4:37
motivsuche 18:37
mountain 9:36 28:36
mountains 28:75
move 0:28 6:28 19:28 31:138
movement 16:37
moves 31:37
movie 23:104
movies 23:37
moving 0:37
much 7:27 10:27 19:27 25:63 26:27
muffins 7:75
muffled 12:75
mug 11:75
mugs 11:37
muscheln 10:37
music 3:36
musical 3:37
musik 3:30 32:30
muss 7:28 14:64 19:64 26:28
möbel 30:37
möchten 18:37
möglich 28:37
müssen 19:36 20:36
nachbarländern 23:37
nachbearbeiten 12:37
nachbearbeitung 6:37
nachhall 12:75
nachholen 2:37
nachsingen 3:37
nacht 7:36 14:36
nachtaufnahme 5:37
nachthimmel 8:104
nachträglich 22:75
nachts 5:37
nachvollziehbare 4:37
nadel 15:126
nahaufnahme 5:75
naht 15:126
nahtlos 6:37
nails 30:75
narrative 4:37
narrator 4:37
nass 14:37
natural 16:75
natürlich 21:37
natürlicheren 21:37
navigate 25:75
navigation 25:104
near 8:33 18:33
nebel 14:37
neben 8:37
nebenrolle 17:75
nebula 8:37
need 4:27 11:27 18:27 19:63 28:27 30:27
needle 15:126
needles 15:37
needs 7:36 19:36
nehme 12:37
nehmen 1:36 17:36
nested 24:75
neue 19:36
neuerdings 0:37
new 18:32 19:32
next 1:30 6:30 18:30 31:30
nicht 3:30 7:30 8:30 24:68 25:30
niederschlag 14:37
night 5:71 8:33 18:33
nightfall 8:37
noch 1:30 4:30 17:30 28:30
noise 12:102
noon 14:75
nordbalkon 0:37
notation 3:37
note 17:37
noten 3:37
notenblatt 3:37
notenkopf 3:37
notes 2:75
nothing 2:37
notizen 2:75
noun 29:75
nudeln 26:37
nur 16:36 31:36
nutze 5:37
nutzen 2:37
nutzer 25:37
nächste 2:36
nächsten 2:33 7:71 28:33
nägel 30:37
nähe 15:36
nähen 15:102
nähmaschine 15:37
nährstoffe 0:37
nähte 15:37
nähten 15:37
oberfläche 25:36 30:36
objects 22:37
objekte 22:37
objektentfernung 22:37
objektiv 5:75
observe 8:37
ocean 10:37
oder 14:37
ofen 7:73 11:34
ofenbrand 11:37
off 9:36 13:36
offshore 10:37
oft 0:33 21:33 27:33
often 9:37
ohr 3:37
ohrwurm 3:75
oil 26:36 30:36
oktober 28:37
older 20:104
once 8:36 31:36
one 8:30 13:30 19:30 31:30
onions 26:75
open 10:37
opening 4:69 6:32 31:69
opponent 31:104
orbit 8:104
orbits 8:37
orchid 0:37
order 29:37
ordne 25:37
organisiert 17:37
ort 18:37
our 8:68 20:30 23:98
out 6:29 7:29 15:29 16:29 27:66 30:29
outdoor 18:37
outdoors 0:37
outfit 20:144
outfits 20:37
outgrow 0:37
outside 0:37
oven 7:75
ovenproof 7:37
over 3:30 12:30 27:68 31:68
overcast 14:37
overexposed 5:37
overly 26:37
overnight 7:30 14:30 28:98
overseas 23:37
overwatering 0:37
own 12:36 31:36
owner 18:37
owns 18:75
ozean 10:37
paar 27:37
pace 27:160
pacing 6:37
pack 28:36
paddington 1:37
page 25:37
pair 25:37
palette 25:37
pan 5:37
parameter 24:37
parameters 24:37
parking 18:36
parkplätze 18:37
part 10:36 28:36
particles 22:104
partikel 22:75
partitur 3:37
pass 28:36
passe 25:75
passen 3:33 20:33
passenden 23:37
passenger 1:37
passt 3:34 17:34 20:34
past 29:37
pasta 26:37
pastry 7:37
path 21:37
paths 28:75
patt 31:37
pattern 15:37
pauken 2:37
pause 6:71 27:71
pausen 6:33 19:102
pawn 31:126
pawns 31:37
peak 28:37
peaking 12:37
peaks 28:37
pedal 9:126
pedale 9:104
pedals 9:37
pegel 12:75
pepper 26:37
percussion 3:37
performance 16:104
performer 17:75
performers 17:37
permission 18:75
permissions 18:37
permit 18:124
person 5:34 13:34 20:34
perspective 22:37
perspektive 22:37
perücke 20:37
pfad 21:37
pfade 28:37
pfanne 26:75
pfeffer 26:37
pfeifen 12:37
pflanze 0:37
pflanzen 0:37
photograph 5:36
photography 5:36 19:36
photos 5:75
phrases 29:37
piano 3:34
pick 17:37
picture 6:37
pictures 5:104
piece 31:37
""",
"""
pieces 30:33 31:102
pier 10:37
pins 15:37
pitch 23:37
place 13:37
plan 23:33 28:33
plane 19:34
planer 30:37
planeten 8:126
planetenring 8:37
planets 8:104
plank 30:37
planks 30:37
planning 19:37
plants 0:75
planung 19:37
platform 1:75
platforms 23:37
platt 9:37
plattformen 23:37
platzt 15:37
play 3:33 17:102
playback 12:37
plot 4:104
plural 29:104
polishing 30:37
poor 0:37
porcelain 11:37
portrait 5:75
porträt 5:36 17:36
porzellan 11:37
posen 21:37
poses 21:75
post 22:104
poster 25:37
postproduction 6:37
posture 16:37
pot 0:34 11:34 26:34
potter 11:75
pottery 11:96 32:12
potterywheel 11:37
potting 0:37
practice 2:34
practise 3:36
practising 3:37
predict 14:37
premiere 23:144
premises 18:75
prepare 2:37
present 29:37
pressure 9:37
primary 25:37
principal 19:75
privatem 18:37
privaten 18:37
pro 21:36 27:36
probe 16:144
proben 16:75
production 19:75
produktionstage 19:37
program 24:126
programm 24:75
programmfehler 24:37
programmieren 24:75
programmierung 24:37
programming 24:34
promote 31:37
pronounce 29:37
pronunciation 29:37
proofing 7:37
property 18:75
protagonist 4:126
prototyp 25:37
prototype 25:37
prüfe 1:36 12:36
prüfung 2:71
prüfungen 2:37
prüfungsstoff 2:75
prüfungsvorbereitung 2:37
public 18:37
publikum 23:104
pull 8:36 10:36
pump 9:37
puncture 9:37
punctured 9:37
punkte 8:37
puste 27:37
put 11:37
queen 31:37
quellcode 24:37
quer 31:37
questions 29:37
quick 6:36 26:36
quiet 1:37
quietschende 9:37
quiz 2:37
race 27:75
rad 9:37
radfahren 9:37
radsport 9:37
radweg 9:37
rail 1:37
railcard 1:37
railway 1:37
rain 14:126
raincoat 14:37
rainy 14:37
rakete 8:37
rand 11:37
raster 25:37
rathaus 18:37
rattling 9:37
rauschen 12:104
reach 8:34 23:34 28:34
read 2:37
readability 25:104
readable 25:37
reading 2:37
reagiert 24:75
realistic 22:75
rear 9:75
rearrange 6:37
recall 2:37
recedes 10:37
receding 10:37
rechte 23:37
recipe 26:37
recording 12:144
recut 6:37
rede 29:37
reduce 12:71 13:33 26:33
reef 10:104
reflection 13:75
reflections 13:37
reflective 13:37
reflector 13:104
reflektor 13:104
refrain 3:160
refuses 7:37
regen 14:153
regenschauer 14:37
regenschirm 14:75
regie 16:124
regieanweisung 16:37
regionalbahn 1:37
regionalzug 1:37
regisseur 16:37
regisseurin 16:37
regnen 14:37
rehearsal 16:138
rehearsals 16:37
rehearse 16:75
rehearsed 16:37
reichen 1:37
reicht 17:37
reifen 9:37
reis 26:75
reißt 11:34 15:73
reißverschluss 15:104
release 23:160
remember 2:36 29:36
removal 22:37
remove 6:68 12:30 22:30
render 22:37
rendering 22:75
rendern 22:37
rennen 27:37
rent 18:73
rented 18:37
repair 30:37
reparieren 30:37
repetition 2:37
repetitive 3:37
replace 9:33 22:102
reported 29:37
repot 0:75
repotting 0:37
require 17:36 29:36
required 19:37
reschedule 19:75
reservation 1:37
reserve 1:37
reserved 1:37
reservieren 1:37
reservierter 1:37
reservierung 1:75
responding 24:37
responsive 25:37
restart 27:37
reste 26:75
restrained 16:75
resume 17:36 27:36
retain 2:37
retreat 10:75
rette 26:37
retten 26:37
return 1:34
retusche 22:37
retuschieren 22:75
reuse 26:37
reveal 4:75
reverb 12:75
review 2:36
revision 2:126
rezept 26:37
rhythm 3:126
rhythmus 3:36 16:36
rice 26:126
richtig 9:37
richtige 1:36 16:36
richtigen 1:37
rid 13:37
riding 9:37
riff 10:37
rigging 21:75
right 9:36 17:36
rights 23:37
rim 9:37
ringe 8:37
rise 7:104
rises 10:36 14:36
rising 7:37
risse 11:75
ritzel 9:37
rival 4:37
rochade 31:75
rocket 8:37
rocking 30:75
rocky 8:36 28:36
rohfassung 6:37
rohton 11:37
role 17:36
rolle 17:75
rollenarbeit 16:37
rolls 7:75
rollt 0:37
rook 31:75
room 5:37
roots 0:126
rosen 0:37
roses 0:37
rotoscoping 22:37
rotoskopie 22:37
rough 30:37
roughcut 6:37
route 28:126
rubs 9:37
ruckler 6:37
rucksack 28:124
ruhen 7:37
rules 29:37
run 27:37
runde 17:36 27:36
runner 27:37
runners 27:37
running 27:144
runtime 24:37
räume 18:37
rückblende 4:104
rühren 7:37
saddle 9:37
safest 28:37
sagen 14:37
salt 26:37
salty 26:75
salz 26:126
salzgehalt 10:37
salzig 26:37
salzwasser 10:37
same 20:34 25:34
sand 10:102 30:33
sandbank 10:75
sanding 30:37
sandpaper 30:37
sanft 6:37
satellit 8:37
satellite 8:37
sattel 9:75
saturn 8:37
satz 29:73
satzbau 29:37
satzende 29:75
sauce 26:160
sauerteig 7:37
saum 15:126
saumzugabe 15:37
save 24:104
saw 30:75
sawdust 30:37
scales 3:37
scan 25:75
scene 4:69 20:69
schach 31:120
schachbrett 31:37
schachfigur 31:37
schachfiguren 31:37
schachmatt 31:37
schachspiel 31:37
schachzug 31:37
schaffe 1:36 28:36
schaffen 27:37
schale 11:104
schalten 9:37
schaltfläche 25:37
schaltflächen 25:37
schaltung 9:37
scharf 26:37
scharfstellen 5:37
schatten 13:126
schattenwurf 13:37
schauspiel 16:37
schauspieler 17:75
schauspielerin 17:37
schauspielerkleidung 20:37
schauspielern 16:37
schedule 19:126
schedules 19:37
scheduling 19:75
scheinwerfer 13:37
scherben 11:37
schirm 14:144
schlafen 28:37
schlagen 31:75
schlagschatten 13:37
schlagzeug 3:37
schlapp 0:75
schlecht 25:37
schleife 21:34 24:73
schleifen 24:36 30:36
schließt 24:37
schluss 4:37
schläuche 9:37
schlüsselbilder 21:104
schlüsselbildern 21:37
schmuck 20:37
schnee 14:75
schneiden 6:37
schnellsten 28:37
schnitt 6:69
schnitte 6:75
schnittfolge 6:37
schnittmuster 15:37
schnittprogramm 6:37
schnittpunkt 6:37
schnittsoftware 6:37
schon 4:34 7:34 27:34
schraube 30:37
schrauben 30:104
schreibe 4:37
schreiben 4:37
schrift 25:104
schriftart 25:75
schriftgröße 25:37
schritt 21:37
schrumpfen 11:37
schrühbrand 11:37
schuhe 20:73
schule 2:37
schurke 4:37
schwenk 5:37
schweren 28:37
schwierige 16:37
schwung 21:37
schärfe 5:71 26:71
schärfentiefe 5:104
schüssel 11:37
schütze 31:37
score 3:37
scouting 18:73
scratches 30:37
screen 25:37
screening 23:104
screenings 23:37
screenplay 4:75
screens 25:37
screws 30:75
script 4:36
sculpt 11:37
sea 10:104
seam 15:37
seams 15:37
seashells 10:37
seasoning 26:75
seat 1:126
seawater 10:75
seaweed 10:37
second 4:30 11:68 13:30 17:30 31:30
seconds 6:37
secret 4:37
see 8:37
seedlings 0:126
seeds 0:75
seetang 10:37
sehe 1:36 8:36
sehen 25:37
seide 15:37
sein 11:33 19:102
seite 13:36 25:36
seitenaufbau 25:37
sekunden 6:37
selection 17:37
selftape 17:37
sell 23:73
seltensten 15:37
send 17:75
sensible 27:37
sensor 5:75
sentence 29:75
sequence 6:104
sequenz 6:37
serif 25:37
service 1:104
services 23:37
sessions 2:36
set 12:28 13:28 19:155
setting 21:37
setups 19:37
setze 31:37
setzen 29:36
setzlinge 0:37
several 6:37
sew 15:37
sewing 15:102
shader 22:126
shadow 13:126
shadows 13:104
shake 9:37
shallow 10:37
shaping 11:37
sharp 5:104
sheet 3:37
shells 10:37
shifting 9:75
shifts 14:37
shine 8:37
shirt 20:34
shoes 20:71 27:33
shoot 18:118 19:94
shooting 8:32 19:124
shoots 18:37
shore 10:75
shoreline 10:75
short 23:37
shorten 6:104
shortlist 17:104
shots 5:34 6:73
show 14:33 23:33 28:33
showcase 23:37
showers 14:75
shown 23:75
showreel 17:75
shrinkage 11:37
shutter 5:75
sicherheitsseil 22:75
sichern 15:37
sichtbaren 6:37
sides 11:37
sie 20:36 25:36
sieht 6:37
silence 6:37
silent 16:37
silk 15:37
similar 29:37
simulation 22:104
sind 5:36 27:36
sing 3:37
singing 3:37
singular 29:37
sinnvoll 27:37
sit 1:36
site 18:37
sites 18:37
sitzplatz 1:75
size 25:36
skeleton 21:37
skelett 21:37
skies 14:75
skillet 26:75
skin 13:37
skip 9:36 31:36
sky 8:36 22:36
skyline 22:37
slide 21:37
slip 9:37
slippery 15:37
slow 21:37
slower 3:36 27:36
small 0:34 25:34
smaller 9:36
smoke 22:75
smooth 21:73 30:34
smoothly 6:37
snapping 15:37
sneakers 27:37
snow 14:37
soaked 14:37
sobald 24:37
sofort 25:37
soft 5:37
softbox 13:37
soften 13:126
software 24:75
softwareentwicklung 24:37
soil 0:75
soll 14:29 17:66 19:29 20:66
sollen 25:37
sollte 0:71 21:33 27:33
someone 17:37
somewhere 28:37
song 3:36
songwriter 3:37
sonne 8:37
sonnenschein 14:37
sonnig 14:37
soon 4:36 23:36
sortiere 17:37
sound 3:34 29:34
sounding 3:37
sounds 3:37
soup 26:75
source 24:37
sourdough 7:104
spacecraft 8:37
spaced 2:37
spacing 25:75
spannung 4:75
spannungsbogen 4:37
spare 20:75
sparks 22:37
speaker 12:37
special 28:37
speech 12:36 29:36
speed 5:34 21:34 27:34
speichen 9:37
speichern 24:75
spelling 29:37
sperrholz 30:37
spezialeffekte 22:37
spice 26:37
spices 26:37
spiegelung 13:75
spiel 16:75
spielen 16:37
spielweise 16:37
spinning 11:37
splice 6:75
split 6:36
spoken 12:75
spokes 9:75
spot 25:75
spotlight 13:104
sprache 29:75
sprechpause 12:37
springen 31:104
springer 31:126
springt 9:104
sprint 27:126
sprout 0:37
sprung 6:75
sprünge 11:75
spur 8:37
squares 31:37
stage 16:37
staging 16:75
stain 30:36
stale 7:37
stalemate 31:37
stamina 27:75
star 8:75
stargazing 8:37
starken 29:37
stars 8:124
start 19:30 24:30 27:30 30:30
starten 24:37
startseite 25:126
startup 24:75
static 12:37
station 1:33 32:1
statisten 17:36 20:36
stativ 5:37
stauden 0:37
stay 28:73
stays 7:34 10:34 11:34
steady 27:75
steam 26:37
stecken 15:37
steep 28:126
steg 10:37
stehenden 18:37
steht 10:33 29:71 31:33
steif 16:36 21:36
steige 1:37
steigern 4:37
steil 28:37
steile 28:37
steilen 28:37
steingut 11:37
steinhart 7:37
stelle 9:102 13:33
stellen 7:37
""",
"""
stems 0:37
sternbild 8:75
sterne 8:36
sternenlicht 8:37
sternschnuppe 8:37
sternwarte 8:37
stick 2:37
sticky 7:75
stiff 16:37
stil 20:37
still 1:75
stilvoll 20:37
stimme 3:28 12:155 25:28
stimmen 12:34
stirn 13:75
stitch 15:75
stitched 15:37
stock 26:37
stoff 2:68 15:122
stoffkante 15:37
stoffkanten 15:37
stoneware 11:37
stop 2:66 3:29 9:29 13:29 15:29 30:29
stops 24:37
store 20:36
storm 14:104
story 4:37
storyline 4:37
storytelling 4:37
stove 26:37
strahlen 8:37
strand 10:100
strategie 31:37
stream 23:37
streaming 23:126
strecke 27:75
streifen 8:36 23:36
streiten 16:75
stretch 15:75
strong 10:37
stronger 10:37
strophe 3:75
strophen 3:37
strände 10:37
strömung 10:75
stuck 15:37
studio 18:75
studium 2:37
study 2:68 32:14
studying 2:37
stuhl 30:37
stuhlbein 30:37
stunden 19:37
stuntman 22:37
stuntseile 22:37
sturm 14:75
style 20:37
ständig 9:37
stärker 8:37
störenden 13:37
störendes 12:37
störgeräusche 12:37
stück 27:37
subject 13:73 22:34
subjects 5:37
submission 23:37
submissions 23:37
substantiv 29:37
suffix 29:37
sugar 7:37
summit 28:104
sun 8:75
sunlight 0:34 8:73
sunny 14:37
sunset 8:33 22:33 28:71
sunshine 5:34 14:73
suppe 26:124
supporting 17:37
supposed 11:37
surf 10:37
surface 11:36 30:36
surfers 10:37
surprising 4:37
survive 0:37
suspense 4:75
swap 22:36
symbole 25:75
sync 6:75
syntax 24:104
syntaxfehler 24:37
szene 4:73
szenenprobe 16:37
szenenwechsel 6:37
säen 0:37
säge 30:104
sägen 30:75
sätzen 12:37
säumen 15:37
table 30:73
tag 7:30 10:30 19:30 28:30
tageslicht 13:37
tagesplan 19:37
tailor 15:37
tailoring 15:37
take 8:36
takes 6:37
takt 3:37
tal 28:104
talent 17:104
talentsuche 17:37
tape 17:37
tasse 11:126
taste 26:37
tausche 9:37
team 19:37
tear 15:37
teig 7:172
teigruhe 7:37
telescope 8:33 32:1
teleskop 8:142
tell 7:34 29:73
temperatur 14:37
temperature 14:75
tempo 3:37
ten 20:36 27:36
tense 29:104
tenses 29:37
tensing 3:37
termine 19:75
tests 24:126
textbook 2:37
texturen 22:37
textures 22:37
thank 17:37
theater 23:37
theaters 23:37
theatrical 23:104
their 16:75
them 0:36 12:36
there 28:36
these 6:36 29:36
thick 30:37
thicken 26:37
things 29:37
this 10:24 11:24 14:24 18:60 29:60 30:24
thread 15:104
threads 15:37
threatened 31:37
three 2:37
through 8:33 15:33 16:71
thunder 14:37
thunderstorm 14:37
ticket 1:104
tickets 1:37
ticketschalter 23:37
tidal 10:37
tide 10:75
tides 10:124
tiefenkarte 22:37
time 7:30 8:30 18:30 19:30
timeline 6:157
times 19:37
timeslot 19:37
timetable 1:37
timing 19:36 21:36
tips 0:37
tire 9:75
tisch 30:37
tisches 30:37
tischler 30:37
tischplatte 30:104
together 32:3
tomaten 0:75
tomato 0:37
tomatoes 0:75
tomorrow 14:71
ton 11:75
tonart 3:75
tonaufnahme 12:36
tonerde 11:37
tonfolge 3:37
tonight 8:34 14:34 26:34
tonleiter 3:37
tonspur 12:37
too 0:34 4:34 21:34
tools 30:75
top 21:37
topf 26:75
topfpflanzen 0:37
tour 28:36
track 12:37
tracking 5:37
trackingpunkte 22:37
trage 19:37
tragen 20:75
trail 28:126
trails 28:75
train 1:109 32:64
training 27:102
transfer 1:37
transition 6:75
transitions 6:104
translate 29:37
translation 29:37
travel 8:75
trees 5:37
trekking 28:75
treppenhaus 12:37
treten 9:37
tricktechnik 22:37
trifft 3:37
trim 0:33 6:102
trimmen 6:75
trimming 6:75
tripod 5:37
tritt 9:37
trocken 14:37
trockenen 10:37
trocknen 11:126
trotz 0:36
trousers 20:36
truth 4:37
trägt 20:37
tube 9:37
tune 3:104
tungsten 13:37
turm 31:104
turn 7:32 12:32 14:32 26:32 31:32
tuxedo 20:37
tween 21:37
tweening 21:37
twice 12:36 31:36
twinkling 8:37
twist 4:104
two 6:27 8:27 17:27 25:63 29:27 30:27 31:63
typeface 25:37
typografie 25:75
typography 25:37
tyre 9:75
täglich 10:37
töne 3:75
töpfer 11:37
töpferei 11:37
töpfern 11:75
töpferscheibe 11:37
töpferware 11:37
umbau 19:37
umbrella 14:75
umkleide 20:37
umlaufbahn 8:37
umsteigen 1:75
umstieg 1:37
umtopfen 0:75
umziehen 20:37
under 13:36
underwater 10:37
undone 15:37
unerwünschte 22:37
unexpected 24:37
unit 24:37
universe 8:37
university 2:37
universum 8:37
unnatural 16:37
unnatürlich 21:37
unravel 15:75
unregelmäßige 29:37
unscharf 5:75
unser 23:37
unserem 23:37
unseren 0:37
unten 15:37
unter 9:37
unteren 0:37
unterricht 2:36
unterschied 29:37
unterwegs 28:75
unwanted 22:37
unübersichtlich 25:37
upcoming 2:37
uphill 9:37
usability 25:37
usually 23:37
valid 1:37
valley 14:33 28:102
variablen 24:37
variables 24:37
varnish 30:37
vary 10:37
vase 11:75
vater 20:37
vegetable 26:37
vegetables 0:34 26:73
venue 18:37
venues 23:37
verb 29:144
verben 29:104
verbessere 27:37
verbessern 2:36 16:36
verbinde 32:32
verbinden 6:36 30:36
verbindung 1:37
verbs 29:104
verdünnen 26:37
verfärben 0:37
verfügbarkeit 19:37
vergangenheit 4:36 29:36
vergessen 2:75
verhindere 11:66 13:29 15:29 24:66 30:29
verkaufen 23:75
verlassen 18:37
verleih 23:104
verleihen 23:37
verliert 9:37
vermeide 12:37
vermeiden 2:36 13:36
vermieter 18:37
vermittelt 16:37
vermittle 16:37
verpassen 1:37
verpasster 1:37
verpatzte 2:37
verrat 4:37
verrauscht 5:37
versalzen 26:37
versalzene 26:37
verschachtelten 24:37
verschiebe 6:36 19:36
verschieben 6:34 19:73
verschlusszeit 5:75
verschwinden 22:75
verschwindet 10:37
verschwommen 5:75
verse 3:104
verspätet 1:37
verspätete 1:37
verspätung 1:104
verständlich 12:37
verteile 19:36
verteilen 2:37
vertrieb 23:37
vertrocknet 0:37
verwackeln 5:37
verwackelt 5:37
verwerten 26:37
verwischt 5:37
verzieht 11:37
verändere 5:37
verändern 10:75
veröffentlichung 23:75
videos 6:37
videospuren 6:37
viel 7:69 26:69
viele 3:32 8:32 17:32 21:32 27:32
vielen 17:37
vier 1:37
viewpoint 28:37
villain 4:102 20:33
visible 6:73 8:34
visitors 25:75
visual 22:37
visuell 22:37
vita 17:37
vocabulary 2:36
vocal 12:37
vocals 12:37
voice 12:75
voices 12:37
vokabeln 2:37
volume 12:37
vom 26:34 28:73
von 4:29 10:29 13:29 22:29 29:29 30:29
vor 0:24 2:60 7:24 12:24 16:60 20:24 23:24
voraus 14:37
vorbereiten 2:36 4:36
vordergrund 5:37
vorderrad 9:37
vorführen 23:37
vorführung 23:37
vorgeschichte 4:37
vorhersage 14:75
vorlesung 2:75
vorspiel 17:37
vorsprechen 17:126
vorstellungen 23:37
vortag 26:37
vorverkauf 23:37
vorziehen 19:37
wackelt 30:75
wagen 1:75
walk 21:75
walking 14:37
wanderer 28:37
wandern 28:73
wanderstiefel 28:37
wanderstöcke 28:37
wanderung 28:68 32:14
wanderweg 28:75
wanderwege 28:37
wann 0:55 8:21 10:55 11:21 14:55 19:84 26:21
want 18:37
wardrobe 20:155
warehouse 18:75
warmup 27:37
was 2:18 7:18 9:18 12:18 13:18 20:102 32:46
waschen 15:75
wash 15:37
washing 10:37
wasser 0:33 10:102
wasserstand 10:37
water 0:34 10:34 26:34
watering 0:75
waterproof 14:75
watery 26:37
watt 10:37
waveform 12:37
waves 10:104
way 27:37
wear 20:104
weather 14:34
webdesign 25:37
webpage 25:37
webseite 25:37
website 25:37
wechsel 6:37
wechselhaft 14:37
wechseln 0:36 9:36
week 0:36 18:36
weekend 14:36
weg 6:36 13:36
wege 28:37
wegschneiden 6:37
weiche 13:37
weicher 13:37
weichlicht 13:37
weightless 21:37
weit 10:37
weitere 17:37
weiteren 19:37
weiterfahrt 1:37
weitesten 10:37
weitwinkel 5:37
welchem 1:75
welchen 15:36
welcher 28:37
welches 15:36 20:36
welk 0:37
well 4:37
wellen 10:122
wellt 15:37
weltall 8:75
weltweit 23:37
wen 18:36
wende 18:36
wendepunkt 4:37
wendung 4:126
wenig 5:75
wenigen 27:37
weniger 0:36 12:36
wenn 1:30 5:30 7:30 18:30 29:30
wer 17:33 23:71
werden 0:36 5:36
werkbank 30:73
werkstück 30:37
werkzeug 30:37
weshalb 0:36 29:36
wet 14:37
wetter 14:33 32:1
wetterbericht 14:37
wettkampf 27:37
wheel 9:122 11:68
wheels 9:37
where 1:57 6:22 10:22 13:22 17:22 20:22 23:22 32:17
whether 29:37
while 5:29 7:29 11:29 24:29
whisk 7:37
who 18:140 23:66
whole 2:37
wideangle 5:37
wider 5:71 23:71
wieder 0:30 6:30 15:30 27:30 30:68
wiederholen 2:37
wiederholung 21:37
wieso 11:71 15:33 27:33
wig 20:37
will 0:22 5:57 13:22 14:145 24:22
wilt 0:37
wilting 0:37
wind 14:142
windig 14:37
window 1:34 24:73
wipe 30:37
wir 14:28 18:94 23:64
wird 5:32 10:32 14:32 25:32
wire 22:37
wires 22:75
wirken 16:36 20:36
wirkt 5:34 21:34 25:34
without 0:27 2:27 3:27 5:27 6:63 13:27 27:27
wobble 9:75
wobbling 9:37
wobbly 30:104
woche 27:36
wochenende 14:75
wolken 14:104
wolle 15:37
womit 26:37
wood 30:75
wooden 30:104
woodworking 30:73
wool 15:37
woran 7:36 24:36
word 29:75
words 12:34 29:73
work 6:37
workbench 30:37
workout 27:37
works 15:73
worn 20:37
wort 29:69
wortformen 29:37
wortstellung 29:37
would 3:32 4:32 8:32 12:32 20:32
wrap 19:37
writing 4:37
wurzeln 0:75
wut 16:75
wähle 5:36 13:36
während 16:75
wörter 29:37
würze 26:37
würzen 26:37
yarn 15:37
years 20:37
yeast 7:75
yellow 0:37
yesterday 26:37
york 1:37
you 17:33 32:1
younger 17:37
zehn 1:37
zeichentrick 21:37
zeichentrickfigur 21:37
zeichnung 21:37
zeige 4:37
zeigen 16:75
zeigt 24:37
zeit 19:36
zeitbedarf 19:37
zeitfenster 19:37
zeitform 29:37
zeitformen 29:37
zeitleiste 6:37
zeitplan 19:75
ziehen 14:29 31:157
zieht 10:120 20:66
ziel 27:37
zielgruppe 25:37
zimmerpflanze 0:104
zipper 15:104
zoom 5:75
zooming 5:37
zubereiten 26:37
zucker 7:37
zufahrt 18:37
zug 1:134 31:26 32:7
zugang 18:37
zugausfall 1:37
zugfahrt 1:37
zur 2:30 17:68 28:68
zurück 10:102
zurückweichen 10:37
zusammen 7:69 30:32
zusammenfallen 7:37
zusammenfügen 6:37
zuschauer 23:75
zuschneiden 15:36 30:36
zusätzliche 19:37
zutaten 26:37
zwei 6:132 13:24 21:24 30:24 31:24
zweimal 10:104
zweite 17:37
zweiten 20:75
zwiebeln 26:104
zwischen 3:26 6:90 8:26 12:26 21:26 29:26
zwischenbilder 21:37
zwischenprüfung 2:75
züge 31:37
~aach 1:37
~aban 18:75
~abel 2:34 22:73
~aben 2:68 14:30 17:30 26:30
~abfa 1:126
~abge 10:37
~abil 19:32 25:124
~abin 28:75
~abkü 11:37
~abla 19:34 21:73
~ablä 21:37
~abou 4:37
""",
"""
~abri 15:124 18:32
~abro 23:104
~absc 26:33 30:102
~abst 8:29 24:96 25:66 28:29
~abte 1:37
~abul 2:36
~abwe 3:37
~acce 18:94 20:94 25:28 29:28
~acec 8:37
~aced 2:37
~aces 5:37
~achb 6:33 12:33 23:33 31:33
~ache 1:21 3:55 7:21 13:21 25:55 29:144
~achf 31:75
~achh 2:34 12:73
~achm 31:37
~achs 3:36 31:36
~achv 4:37
~achz 31:37
~acia 16:75
~acin 6:34 25:73
~ackb 7:37
~ackd 18:36 22:36
~acke 5:48 7:99 9:16 12:16 14:48 20:99 30:48
~ackf 7:37
~ackg 5:66 12:96 17:29 22:29
~acki 5:30 11:68 22:68 30:30
~ackl 12:73 13:34
~acko 2:36 7:36
~ackp 7:36 28:36
~acks 4:34 11:73
~ackt 9:37
~acku 20:37
~ackz 7:37
~acou 12:37
~acro 8:37
~acte 4:100 20:32 21:32
~acti 2:23 3:58 16:87 25:87
~actl 3:37
~acto 16:89 17:89 18:89 20:60
~actr 17:37
~acts 2:37
~adab 25:126
~addi 1:33 6:33 26:71
~addl 9:37
~adel 15:126
~aden 15:100 17:32 18:32
~ader 22:126
~adfa 9:37
~adhe 9:37
~adin 2:37
~adje 29:104
~adju 5:71
~adli 19:104
~adow 4:28 13:170
~adph 12:144
~adre 9:34
~adsh 17:126
~adsp 9:37
~adun 17:37
~adwe 9:37
~afah 5:37
~afen 18:36 28:36
~afes 28:37
~affe 1:29 10:29 27:29 28:29
~afie 5:33 25:71
~agai 7:33 9:33 10:33 27:33
~agel 14:37
~agen 1:57 10:22 14:22 17:85 20:57 31:57
~ages 13:34 19:34 28:34
~agie 24:75
~agin 16:75
~agon 4:144
~agsc 13:37
~agze 3:37
~ahau 5:75
~ahea 1:36 23:36
~ahle 8:37
~ahlz 26:75
~ahme 5:112 12:112 18:24 19:24
~ahnf 1:37
~ahnh 1:68 18:30
~ahns 1:75
~ahre 8:34 9:34
~ahrg 1:37
~ahrk 1:75
~ahrp 1:37
~ahrr 9:166
~ahrt 1:155 5:28 18:28
~ahtl 6:37
~aila 19:37
~ailc 1:37
~aill 9:37
~ailo 15:75
~ails 28:71 30:71
~ailw 1:37
~aina 0:37
~ainc 14:37
~aine 0:34 16:73
~aini 27:142
~ains 9:34 28:73
~aint 12:34 27:73
~ainy 5:73 14:34
~aisl 1:37
~aked 7:36 14:36
~aker 12:34 27:34
~akes 3:32 6:32 8:32 9:32
~aket 8:34
~akin 7:66 9:29 12:29
~akko 3:126
~aktu 1:36 19:36
~akze 29:75
~alan 32:3
~alax 8:144
~alba 1:37
~alco 0:75
~alec 29:37
~alef 22:37
~alek 29:37
~alem 31:37
~alen 17:116 19:116 22:27
~ales 3:36 23:36
~alet 25:75
~alge 10:37
~algo 24:75
~alid 1:37
~alig 25:37
~alik 29:37
~alis 22:75
~aliz 12:75
~alke 30:37
~alki 14:37
~alko 0:104
~allb 17:37
~allo 10:33 18:33 19:33 31:33
~alls 10:36 19:36
~allt 19:75
~ally 17:33 22:71 23:33
~alog 4:138
~alon 10:34 15:73
~alpe 28:75
~alpi 28:37
~alsc 3:34 5:34
~altf 25:75
~alth 0:37
~altu 9:34 16:73
~alty 26:75
~alze 26:75
~alzg 10:37
~alzi 26:37
~alzu 1:37
~alzw 10:37
~amag 10:37
~amat 4:104
~ambi 12:34 13:34 31:34
~amer 5:125 16:54 22:20 32:39
~ames 21:160
~amet 24:75
~amic 11:75
~amik 11:144
~amin 5:27 21:27 23:116 27:63
~amma 29:140
~amme 6:27 7:92 30:92
~ammf 24:37
~ammi 2:29 24:120
~ampe 13:104
~ampf 27:37
~ance 1:18 13:18 14:18 16:102 25:18 27:138
~anch 8:75
~andb 10:75
~ande 1:9 6:9 8:39 28:171 29:9 31:39 32:49
~andg 11:37
~andi 17:73 30:34
~andl 4:30 9:68 11:68 18:30
~andm 11:75
~ando 18:75
~andp 30:37
~ands 21:37
~andu 10:75
~andy 17:69 25:69
~anen 19:37
~aner 30:37
~anet 8:183
~anfa 6:75
~anft 6:37
~anfä 27:37
~anga 17:36 21:36
~angf 3:37
~angi 5:73 9:34
~angl 5:37
~angs 6:37
~angu 29:36
~anim 21:223 32:5
~anin 29:37
~anis 17:36
~anks 30:37
~anku 1:75
~ankü 23:37
~anle 16:37
~anne 26:104
~anni 19:37
~annt 11:37
~annu 4:104
~anot 8:34 31:34
~anpr 20:104
~ansc 1:126
~anse 15:37
~ansf 1:37
~ansi 6:142 25:30
~ansl 29:75
~anst 15:33 28:102
~anta 4:37
~ante 13:30 15:68 20:68 22:30
~anti 29:37
~antr 18:37
~ants 0:75
~anun 19:37
~anwe 16:118 24:118
~anyo 0:37
~anze 0:166 2:26 19:26 31:26
~anzi 20:75
~anzs 13:37
~anzu 20:104
~anzö 29:75
~aper 5:102 30:33
~aphy 5:34 19:34 25:34
~apin 11:37
~appe 9:30 10:30 19:30 21:30 22:30
~appi 15:37
~appl 17:69 24:69 30:32
~appr 18:36 23:36
~apse 7:73 11:34
~apsi 11:37
~aptu 31:126
~arac 4:100 20:32 21:32
~aram 24:75
~arat 27:157
~arbe 6:32 12:32 16:32 19:32
~arbp 25:37
~arbt 13:75
~arde 0:87 20:87 32:32
~ardg 31:37
~ardi 1:37
~ardr 20:155
~ards 2:124 30:32
~aree 24:37
~areh 18:75
~arem 15:37
~aren 6:36 14:36
~arer 4:37
~ares 31:37
~arfs 5:37
~arga 8:37
~argu 16:37
~aria 24:75
~arie 30:37
~arin 10:36 12:36
~arke 19:33 25:33 29:33
~arki 18:34 20:34
~arkn 5:37
~arkp 18:37
~arks 22:37
~arkt 23:37
~arli 19:34 26:73
~arly 0:36 4:36
~arlä 23:37
~arme 20:75
~armo 3:104
~armu 27:37
~arni 30:37
~arou 19:30 22:30 25:30 28:30
~arpe 3:71 30:71
~arra 3:30 4:68 6:30 23:30 24:30
~arre 3:37
~arri 1:98 19:68 25:30
~arsa 16:153
~arse 16:102 17:33
~arsh 13:37
~arst 16:153 17:63 20:27
~arth 8:33 10:71 11:33
~arti 3:28 22:138 29:64
~arto 21:75
~arts 25:126
~artu 1:100 24:69
~arve 0:37
~asce 28:37
~asch 4:69 15:100
~asen 11:36 21:36
~ases 29:37
~ashb 4:104
~ashc 2:126
~ashe 10:37
~ashi 10:36 20:36
~asie 11:34 25:73
~asil 29:37
~asin 21:37
~aske 22:104
~ason 26:75
~assr 2:37
~asst 1:33 3:33 17:33 20:33
~assu 6:37
~asta 10:36 26:36
~aste 3:29 8:96 15:29 25:29 26:29
~asti 15:52 17:155 32:37
~astl 10:36 31:36
~astr 7:34 8:73
~astu 9:37
~asur 11:126
~atch 1:66 2:29 3:29 20:29 22:29 30:29
~ated 21:36 24:36
~ateg 31:37
~atel 8:73 24:34
~atem 18:36 27:36
~aten 0:64 18:28 24:28 26:94 31:28
~ater 0:104 10:104 14:52 20:19 22:19 23:52 26:52
~ates 17:34 19:34 20:34
~atfo 1:73 23:34
~atha 18:37
~athe 14:34
~atho 27:157
~aths 28:75
~atic 4:34 12:34 29:34
~atik 29:73
~atis 4:34 17:34 20:34
~ativ 4:36 5:36
~atmi 27:37
~atoe 0:75
~ator 4:36 21:36
~atra 22:37
~atri 23:104
~atta 11:71 30:33 31:33
~atte 7:54 9:54 13:142 15:20 17:20 30:82
~attf 23:37
~attl 9:37
~atur 4:24 8:24 13:60 14:89 16:89
~atzb 29:37
~atze 21:30 29:68 30:68
~atzt 2:36 15:36
~atür 21:104
~aube 30:126
~aubh 16:37
~aubn 18:37
~aubw 4:32 16:69 21:32 22:32
~auce 26:160
~aude 0:37
~audi 4:15 6:47 12:75 17:172 23:75
~auen 27:37
~auer 7:24 14:24 19:24 23:60 27:60 31:89
~aufb 8:36 25:36
~aufe 1:26 21:61 23:61 27:61
~aufg 2:69 7:69 15:32
~aufh 13:71 24:71
~aufk 14:37
~aufn 5:111 12:130 18:23 19:23
~aufs 27:32 28:124
~auft 16:34 27:73
~aufw 27:37
~aufz 27:37
~auge 16:37
~augu 8:37
~auke 2:37
~aule 0:37
~aumw 15:37
~aumz 15:37
~aunc 23:36 24:36
~aupt 1:26 4:61 17:114 18:26 20:26
~ausa 2:37
~ausb 23:37
~ausc 5:64 9:28 12:94 22:28
~ausd 16:33 27:71
~ause 6:90 12:26 19:90 22:26 27:61
~ausf 1:36 15:36
~ausg 13:73 15:34
~ausl 13:68 23:122
~ausp 16:69 17:69 20:32
~ausr 25:34 28:34 30:34
~auss 0:28 5:28 28:64 29:118
~aust 22:37
~ausu 2:144
~ausw 2:64 17:118 23:28
~auto 5:36 24:36
~auts 12:75
~auße 18:71 19:33 27:33
~avai 19:37
~avef 12:37
~avel 8:71 15:71
~aves 0:69 10:100
~avie 3:94 21:64
~avig 25:144
~avin 7:34 13:34
~avoi 13:37
~awat 10:75
~away 6:37
~awdu 30:37
~awee 10:37
~awin 2:37
~awns 31:37
~axfe 24:37
~axie 8:37
~ayba 12:37
~ayed 1:73 19:34
~ayin 15:75
~ayli 13:37
~ayou 25:144
~azed 11:75
~azin 8:36 11:36
~bach 8:73
~bahn 1:149 8:24 18:24
~bake 7:36
~baki 7:69
~bala 32:3
~balc 0:75
~bald 24:37
~balk 0:102 30:33
~band 17:71 18:71
~bank 10:69 30:69
~bare 4:34 6:34 15:34
~bark 19:36 25:36
~barl 23:37
~barr 25:37
~bars 9:75
~batt 7:75
~baue 27:33 31:102
~baum 15:37
~bble 9:71 11:71
~bbli 9:37
~bbly 30:104
~bdes 25:37
~beac 10:102
~bean 18:37
~bear 6:36 12:36
~beat 3:37
~beda 19:37
~bede 29:33 32:1
~bedi 25:75
~bedr 31:37
~beei 32:3
~beet 0:37
~befe 11:36 15:36
~begi 4:30 19:68 23:30 27:68
~beha 2:75
~behe 24:75
~behi 3:36 5:36
~beid 16:37
~bein 30:37
~beit 6:32 12:32 16:32 19:32
~beiz 30:37
~bela 9:37
~bele 13:102
~beli 4:33 5:33 21:33
~beln 2:33 26:102
~benc 30:37
~bend 14:36 26:36
~bene 30:37
~benr 17:75
~benu 25:75
~beob 8:73
~berb 6:37
~bere 2:68 4:30 19:30 26:68
~berf 25:71 30:71
~berg 6:68 28:122
~berh 18:37
~beri 14:37
~bern 17:33 28:102
~berr 4:75
~bers 10:28 25:94 29:64
~besc 11:36 21:36
~bese 17:104
~besi 18:37
~bess 2:68 16:68 27:30 29:30
~best 8:33 15:33 20:33
~besu 25:37
~betw 6:111 12:58 17:23 21:58 25:23 29:23
~bewe 4:50 5:50 17:137 21:164
~bewä 0:37
~bewö 14:37
~bfah 1:126
~bget 10:37
~bhaf 16:37
~bicy 9:69
~bien 12:34 13:34
~bigg 0:37
~bild 5:118 6:16 8:48 20:16 21:135 22:16 25:76
~bile 25:104
~bilg 25:37
~bili 19:32 25:124
~bind 1:27 6:27 26:27 30:27 32:24
~bine 32:32
~bini 22:73
~bino 8:37
~bish 31:104
~bisq 11:37
~bits 8:37
~bjec 5:32 13:69 22:69
~bjek 5:71 22:71
~bküh 11:37
~blac 2:37
~blan 2:75
~blas 11:37
~blat 3:37
~blau 19:32 21:69 26:69
~blec 7:34 12:73
~blei 3:33 7:71 14:33
~blen 4:92 5:63 6:63 13:27 24:27
~bles 0:32 11:32 24:32 26:69
~blic 16:36 18:36
~blik 23:104
~blin 9:34 21:73
~blit 14:37
~bloc 19:37
~bloo 0:37
~blum 0:104
~blur 5:126
~blät 0:144
~bläu 21:37
~blüt 0:75
~bmis 23:75
~bnis 18:37
~boar 1:28 30:94 31:64
~bode 30:37
~bodi 8:37
~boge 4:37
~bohr 30:37
~bole 25:75
~book 1:71 2:33 19:33
~boot 28:126
~boun 21:126
~bout 4:37
~bowl 11:37
~boxo 23:37
~bpag 25:37
~bpal 25:37
~brak 9:104
~bran 10:69 11:100
~brat 26:37
~brea 7:24 19:89 27:132
~brel 14:75
~brem 1:32 9:124
~bren 5:66 11:140
~bret 30:155 31:64
~bric 15:144
~brig 13:126
~brik 18:37
~bril 13:37
~brin 14:109 16:57 23:85 32:1
~broa 23:104
~brot 17:37
~brow 7:37
~brum 12:126
~bröt 7:75
~bsch 26:33 30:102
~bsei 25:37
~bser 8:37
~bsit 25:37
~bsta 8:36 29:36
~bsti 28:37
~bstu 24:75
~bstä 25:75
~bstü 24:37
~btei 1:37
~btem 13:75
~bubb 11:75
~buch 4:136 32:9
~bugg 24:126
~buil 4:33 18:71 27:33
~bula 2:34 8:34
~bung 17:144
~buti 23:37
~buto 23:75
~butt 7:68 24:30 25:98
~buye 23:37
~buzz 12:75
~bwec 3:37
~bwür 4:32 16:69 21:32 22:32
~bäck 7:37
~bäud 18:75
~böse 4:37
~büge 15:37
~bühn 16:37
~bünd 15:37
~cabi 28:75
~cabu 2:36
~cale 3:33 19:102
~call 2:32 17:32 19:100
~cals 12:37
~came 5:66 32:28
~canc 1:37
~cand 17:75
~cant 17:75
~cape 8:37
~capt 31:126
~card 1:32 2:124
~carp 30:75
~carr 1:37
~cart 21:75
~case 23:37
~cast 14:115 17:146 31:14 32:39
~catc 1:71 2:33 3:33
~cate 20:37
~cati 18:164 24:60
""",
"""
~caus 22:37
~ccen 29:37
~cces 18:96 20:96 25:29
~cean 10:37
~cecr 8:37
~cede 10:37
~cedi 10:37
~cela 11:37
~cele 8:37
~cene 4:69 20:69
~cens 23:75
~cent 7:33 28:71 29:33
~cept 24:37
~cera 11:75
~cess 18:96 20:96 25:29
~chac 24:24 31:164
~chad 31:75
~chaf 1:34 27:34 28:34
~chai 9:149 30:132
~chal 9:64 11:94 23:28 25:64
~chan 1:23 5:58 9:23 14:58 16:23 19:23 29:23
~char 4:92 5:92 20:27 21:27 26:27
~chat 13:160
~chau 14:28 16:64 17:64 20:28 23:64
~chba 23:37
~chbe 6:36 12:36
~chbr 31:37
~chec 31:71
~ched 15:26 19:191
~chei 8:29 11:66 13:29 14:29 19:29
~chel 10:37
~chem 1:75
~ches 15:23 20:23 30:58 31:130
~chfi 31:75
~chha 12:71 27:71
~chho 2:37
~chic 4:73 11:34
~chid 0:37
~chie 6:63 19:92 22:63 29:27
~chil 17:36
~chin 15:37
~chir 14:153 25:92
~chla 0:64 3:28 13:28 14:28 28:28 31:64
~chle 21:60 24:89 25:24 30:132
~chli 13:36 24:36
~chlu 1:112 4:24 5:60 15:89 19:24
~chlä 9:36
~chlü 21:126
~chma 31:37
~chme 26:37
~chmo 22:37
~chmu 20:37
~chmä 3:33 13:102
~chne 6:60 14:60 15:24 21:112 28:24 30:24
~chni 5:22 6:160 15:22 22:22
~chnu 8:33 21:33
~chon 4:34 7:34 27:34
~choo 17:34 20:34 27:34
~chor 3:172
~chpa 12:37
~chpl 30:104
~chpu 12:37
~chra 30:126
~chre 4:75
~chri 21:29 25:140 27:29
~chru 11:37
~chrü 11:37
~chse 0:32 6:69 9:32 14:32
~chsi 3:37
~chsl 3:37
~chsp 31:37
~chst 2:64 7:64 8:28 10:28 28:28
~chta 5:37
~chtb 6:37
~chth 8:104
~chti 0:27 1:63 9:27 14:63 16:27 18:27
~chtj 8:37
~chtl 25:104
~chtn 2:75
~chtp 8:37
~chtq 13:75
~chtr 22:75
~chts 5:34 13:34 28:34
~chtu 5:28 11:28 13:64 25:28
~chuh 20:71 27:33
~chul 2:37
~chun 23:104
~chur 4:37
~chvo 4:37
~chwa 10:37
~chwe 5:36 28:36
~chwi 10:32 16:32 21:32 22:69
~chwo 5:75
~chwu 21:37
~chze 20:71 26:33
~chzu 31:37
~chär 5:140 26:66
~chüs 11:37
~chüt 31:37
~cial 16:73 28:34
~ciat 29:37
~cine 23:104
~cing 4:23 6:23 16:23 17:111 21:87 25:58
~cipa 19:75
~cipe 26:37
~city 1:37
~ckbl 4:102 7:33
~ckdr 18:36 22:36
~ckel 5:71 30:71
~cker 7:71 11:33 15:33
~ckes 30:37
~cket 1:112 8:24 14:24 20:89 23:24
~ckfi 21:37
~ckfo 7:37
~ckgr 5:66 12:96 17:29 22:29
~ckie 19:36 30:36
~ckin 5:29 11:66 22:66 30:66
~ckle 6:33 12:71 24:33
~ckli 13:37
~cklu 4:36 24:36
~ckma 31:75
~ckne 0:32 11:124
~ckof 7:37
~ckou 2:37
~ckpa 28:37
~ckpu 7:37
~cksa 28:124
~ckst 4:37
~ckte 22:37
~ckup 20:36 25:36
~ckwe 10:37
~ckze 7:37
~clas 2:32 24:32
~clea 4:32 14:100
~cles 22:104
~clew 9:37
~clic 24:75
~clim 9:32 28:124
~clin 9:73
~clip 6:142 12:30
~clos 5:33 18:33 24:71
~clot 20:104
~clou 14:102 22:33
~clud 17:36 20:36
~clut 25:37
~coac 1:37
~coas 10:124
~coat 14:37
~code 24:37
~codi 24:34
~coll 2:32 7:69 11:69
~comb 32:32
~come 8:36 15:36
~comi 2:36 15:36
~comm 1:75
~comp 0:18 3:18 12:18 22:138 24:122 27:18 28:18
~cond 4:29 6:29 11:66 13:29 17:29 31:29
~conf 4:37
~conj 29:104
~conn 1:126
~cons 6:33 8:33 25:33
~cont 0:30 13:30 20:30 21:68 25:30
~conv 4:30 16:30 17:122
~cony 0:75
~cook 7:33 26:33
~cope 8:33 32:1
~copi 22:37
~cora 10:75
~cord 12:142
~core 3:37
~corr 29:37
~cosm 8:37
~cost 20:122
~cott 15:37
~coul 1:26 4:90 8:26 16:26 23:26
~cour 2:69 16:32 18:69
~cous 12:37
~cout 18:73
~cove 4:37
~crac 11:100 12:69
~craf 8:37
~cram 2:37
~cras 24:126
~crat 30:37
~cree 4:57 22:128 23:109 25:57
~cret 4:37
~crew 30:75
~crip 4:36
~croc 11:37
~crop 12:100
~cros 6:36 8:36
~crum 7:37
~crus 7:104
~cted 24:37
~cter 4:100 20:32 21:32
~ctic 2:34
~ctin 1:32 16:124
~ctis 3:73
~ctiv 13:29 17:66 20:29 22:29 29:66
~ctly 3:37
~ctor 13:73 16:146 17:73 18:73 20:46
~ctre 17:37
~ctur 2:92 5:92 6:27 9:63
~cula 8:37
~culp 11:37
~curl 22:37
~curr 10:102 26:33
~curv 21:37
~cuss 3:36
~cust 17:36 22:36
~cuta 6:37
~cuti 6:37
~cycl 9:114 21:61 32:7
~dabi 25:104
~dabl 25:37
~dale 9:104
~dals 9:37
~dama 10:37
~danc 16:37
~darf 19:37
~dark 5:37
~dars 16:153 17:63 20:27
~date 17:71 19:33 24:33
~daue 19:33 27:71
~daus 5:36 22:36
~dayl 13:37
~dbal 0:37
~dban 10:75
~dche 15:37
~ddin 1:33 6:33 26:71
~ddle 7:71 9:33 31:33
~dead 19:104
~dean 5:37
~debu 24:160
~deff 6:36
~dehn 15:37
~dekl 29:37
~dela 1:142 19:30
~deli 16:100 22:32
~dell 11:36 22:36
~deln 26:37
~demo 16:34 17:73
~deni 0:30 15:98
~dens 7:75
~dent 23:37
~deos 6:75
~depa 1:126
~depe 23:37
~dept 5:36 22:36
~depu 4:37
~dera 9:37
~derg 5:37
~derh 2:36 21:36
~deri 22:75
~dern 5:21 10:55 21:55 22:21 23:21 26:21 28:55
~dero 20:100
~derr 9:37
~ders 14:68 28:68 29:30
~dert 27:36 29:36
~deru 28:68 32:14
~derw 10:33 28:102
~desc 28:75
~desi 25:100
~desp 7:37
~dess 26:37
~dete 17:73 20:34
~deut 4:30 29:68
~deve 24:37
~dfah 9:37
~dfol 21:37
~dgam 31:75
~dgem 11:37
~dger 12:37
~dges 5:34 15:73
~dhel 9:37
~dial 4:134 29:61
~diat 24:37
~dick 14:36 30:36
~dict 14:37
~dida 17:75
~dien 3:28 4:28 23:94 25:64 26:28
~dies 3:63 5:27 8:27 12:27 15:27 24:27 29:27
~diff 1:26 3:26 12:26 13:90 25:26 29:90
~dige 16:71 22:33 23:33
~digi 22:160
~digk 21:37
~digl 2:37
~dini 23:37
~dinn 26:144
~dire 0:24 16:149 24:24
~disa 10:36 22:36
~disc 4:36
~disp 19:37
~diss 6:37
~dist 8:27 12:27 23:92 27:116
~diti 6:22 17:185 27:85
~dito 6:37
~dity 14:37
~dium 2:37
~djec 29:75
~djek 29:37
~djus 5:71
~dleb 9:75
~dleg 31:37
~dles 11:36 15:36
~dlic 12:34 25:34 27:34
~dlin 0:120 19:96
~dlor 18:37
~dlun 4:37
~dmad 11:75
~dmon 22:37
~dnoi 12:37
~done 15:34 18:73
~donn 14:37
~door 0:36 18:36
~dopp 13:37
~doug 7:160
~dowe 30:75
~down 9:75
~dows 13:104
~dpap 30:37
~dpho 12:144
~drai 0:37
~dram 4:104
~drau 5:37
~draw 2:37
~dreh 4:87 18:189 19:159 32:36
~drei 9:37
~dres 20:66 32:28
~drie 11:37
~drif 6:37
~dril 30:75
~driv 18:37
~driz 14:37
~drob 20:155
~droh 31:37
~droo 0:75
~drop 18:36 22:36
~druc 16:36
~drum 3:75
~dryi 11:75
~drüc 25:37
~dsch 6:33 25:102
~dsho 17:126
~dspi 31:37
~dspo 9:37
~dtex 3:37
~duce 4:32 12:69 13:32 26:32
~duct 6:34 19:73
~dukt 19:37
~dule 19:172
~duli 19:75
~dump 12:75
~dune 10:37
~dunk 13:75
~dupl 20:37
~dura 19:33 27:102
~durc 8:32 16:32 27:100
~duri 2:68 12:30 16:98
~dust 30:37
~dweg 9:37
~dwor 30:73
~dyin 2:37
~dyvi 17:75
~däch 2:75
~dämp 12:37
~dübe 30:37
~düne 10:37
~düng 0:75
~dünn 26:75
~düns 26:37
~dürf 0:34 18:73
~each 8:28 10:94 23:28 28:28
~eada 25:126
~eadi 2:37
~eadl 19:104
~eadp 12:144
~eads 15:32 17:124
~eady 27:75
~eagi 24:75
~eake 12:36 27:36
~eaki 12:37
~eaks 19:102 28:33
~eali 22:75
~ealt 0:37
~eami 23:126
~eams 15:37
~eang 5:37
~eani 29:37
~eant 18:37
~eanw 16:37
~earb 6:36 12:36
~eare 4:37
~eari 12:37
~earl 0:34 4:34 19:34
~earn 2:36
~earr 6:37
~ears 9:78 10:17 16:175 20:17 21:17
~eart 8:36 11:36
~ease 9:64 23:155
~eash 10:37
~easi 21:33 25:71 29:33
~easo 26:75
~east 7:75
~eate 23:73 31:34
~eath 14:30 27:98
~eatr 23:104
~eats 3:37
~eave 0:73 25:34
~eavi 7:33 13:33 21:71
~eavy 14:75
~eawa 10:75
~eawe 10:37
~ebar 9:75
~ebde 25:37
~ebel 14:33 26:102
~eben 6:28 8:28 17:64 19:64 24:28 30:28
~eber 14:37
~ebpa 25:37
~ebra 11:37
~ebse 25:37
~ebsi 25:37
~ebug 24:160
~ebul 8:37
~ebäc 7:37
~ebäu 18:75
~ecal 2:37
~ecas 14:124
~eced 10:75
~eces 30:33 31:102
~eche 12:94 17:118
~echn 22:34
~echp 12:37
~echs 0:30 3:30 6:68 9:30 14:30
~echt 23:73 25:34
~ecia 28:37
~ecip 26:37
~ecke 0:32 15:32 26:32 27:69
~eckm 31:75
~econ 4:29 6:29 11:66 13:29 17:29 31:29
~ecor 12:142
~ecra 8:37
~ecre 4:37
~ecte 24:37
~ecto 13:89 16:132
~ects 5:33 22:102
~ectu 2:104
~ecut 6:75
~edal 9:183
~edar 19:37
~edem 9:37
~edes 5:36 10:36
~edeu 29:33 32:1
~edge 5:34 15:73
~edia 24:37
~edic 14:37
~edie 25:73 26:34
~edin 10:37
~edit 6:75
~edle 15:126
~edli 0:126
~edro 31:37
~edte 3:37
~educ 12:71 13:33 26:33
~edul 19:193
~edäc 2:75
~eech 12:36 29:36
~eedl 0:118 15:118
~eeds 0:69 1:32 7:32 19:32
~eeig 15:34 18:73
~eein 32:3
~eeke 14:36
~eels 9:36 21:36
~eeni 21:32 23:124
~eenp 4:75
~eens 22:142 25:30
~eent 24:37
~eeps 7:34 11:34 15:34
~eere 10:37
~eers 18:37
~eerw 10:75
~eeta 10:37
~eete 0:37
~eeti 16:37
~eeze 5:33 24:102
~efac 25:37
~efal 7:37
~efel 28:37
~efen 22:37
~efes 11:36 15:36
~effe 6:28 22:138 26:28
~efle 13:201
~efra 3:157 15:29
~efre 25:37
~efto 26:160
~efus 7:37
~efüh 16:37
~egal 31:75
~egam 31:37
~egel 10:30 12:68 13:68 29:30
~egen 13:76 14:174 31:48 32:6
~eget 0:33 26:102
~eggi 3:75
~eggr 4:75
~egie 16:140 31:29
~egin 4:30 19:68 23:30 27:68
~egio 1:75
~egis 16:36
~egne 14:33 31:102
~egsc 6:37
~egte 5:37
~egul 29:104
~egun 21:172
~ehal 2:73 10:34
~ehar 19:37
~ehba 4:37
~ehbe 19:75
~ehbu 4:136 32:9
~ehea 16:187
~eheb 24:75
~ehen 7:14 14:14 18:115 19:14 20:73 25:14 31:132
~ehge 18:144
~ehin 3:36 5:36
~ehku 18:37
~ehle 0:27 24:181
~ehlt 1:37
~ehme 1:30 12:68 14:68 17:30
~ehmi 18:172
~ehnb 15:37
~ehor 18:155
~ehou 18:75
~ehpl 18:61 19:114 32:7
~ehre 20:34 27:34 29:34
~ehrt 28:75
~ehrz 29:75
~ehsc 11:36 19:36
~ehta 19:157
~ehvo 19:37
~ehwo 19:37
~ehze 19:37
~ehör 17:37
~eibe 4:71 11:71
~eibt 3:33 7:71 14:33
~eidu 20:126
~eier 9:37
~eife 8:22 9:57 12:22 21:22 23:22 24:85 30:109
~eige 1:92 4:63 12:27 16:63 18:27
~eigh 21:37
~eign 0:66 15:29 18:66 30:29
~eigr 7:37
~eigt 24:37
~eihe 23:36 25:36
~eika 2:37
~eile 2:27 19:63 22:27 28:63
~eima 10:104
~eime 0:37
~eina 6:34
~einb 27:37
~einf 7:28 18:28 25:28 32:26
~eing 3:100 7:32 11:32
~einh 7:36 18:36
~einl 17:75
~einn 15:75
~einp 2:71 14:33 19:33
~einr 23:37
~eins 6:116 13:27 32:9
~eint 8:36 26:36
~einw 13:33 23:102
~einz 21:36 29:36
~eise 8:33 12:33 16:33
~eist 6:33 22:71 30:33
~eisu 16:126
~eita 2:34 14:34 19:34
~eitb 19:37
~eitf 19:34 29:73
~eiti 13:36
~eitl 6:37
~eitp 19:75
~eits 20:71 22:71
~eitu 2:34 6:34 19:34
~eitw 5:37
~eize 30:37
~eißt 11:34 15:73
~eißv 15:104
~eken 14:36
~ekki 28:75
~ekli 29:37
~ekse 7:37
~ekte 22:142
~ekti 5:71 22:33 29:33
~ekto 13:104
~ekun 6:37
~elai 11:37
~elas 9:34 15:73
~elay 1:142 19:30
~elbi 21:144
~elde 4:34 24:34 31:34
~elea 23:160
~elec 17:36
~elen 16:34 17:34 21:34
""",
"""
~eler 16:33 17:71 20:33
~eles 8:164 32:5
~elet 21:75
~eleu 13:142
~elev 28:37
~elft 17:37
~elge 9:37
~elgr 25:37
~elha 14:37
~elic 5:36
~elie 4:36 21:36
~elin 6:151 10:61 22:26
~eliv 16:102
~ella 8:33 11:33 14:71
~ellc 24:37
~elli 4:29 8:66 11:29 13:29 22:29 29:29
~ello 0:37
~ells 10:73 28:34
~ellt 15:37
~ellu 6:92 16:27 22:27 23:27 29:27
~elme 9:36
~elmä 29:37
~elod 3:144
~elop 24:37
~elry 20:37
~elsk 8:75
~elsp 31:37
~elta 8:75
~elte 13:34 15:34 24:34
~eltw 23:37
~elun 13:75
~elwe 16:37
~elän 18:104
~emac 11:37
~emas 23:37
~emat 31:37
~embe 2:34 29:34
~embl 16:104
~emei 32:3
~emem 2:36 29:36
~emen 1:36 16:36
~emie 23:144
~emis 18:75
~emlo 27:37
~emob 17:75
~emon 16:37
~emor 2:104
~emot 16:126
~emov 6:66 12:29 22:66
~empe 13:69 14:100
~empf 20:37
~empo 3:37
~empt 18:75
~emse 9:126
~emüs 0:36 26:36
~enar 16:36
~enau 19:36 25:36
~enbi 21:37
~enbl 3:37
~enbr 11:37
~ence 4:23 6:111 12:23 23:87 29:87
~ench 29:71 30:33
~enco 16:37
~ency 12:36 17:36
~enda 19:104
~endg 31:37
~endi 2:66 4:96 29:66
~endl 27:37
~endr 18:75
~ends 31:37
~endu 4:105 6:20 13:20 24:105 27:82 29:54
~ened 31:37
~eneh 18:172
~enem 30:37
~enen 6:27 10:27 12:27 14:63 16:27
~ener 15:37
~enew 32:3
~enfa 7:37
~enfr 19:37
~enfü 6:37
~enge 1:34 17:34 28:34
~engl 13:29 29:140
~engt 5:37
~enha 12:37
~enhe 4:36 29:36
~enie 16:104
~enig 0:32 5:69 12:32 27:32
~enim 15:104
~enka 22:37
~enke 9:69 11:69 21:32
~enko 3:37
~enli 8:33 10:33 13:71
~enly 13:75
~enme 28:37
~enne 7:28 8:94 11:64 24:28 27:28
~enno 11:104
~ennw 5:75
~enpl 4:75
~enpr 2:69 7:32 16:32
~enra 18:37
~enri 8:37
~enro 17:75
~ensc 14:116 22:136
~ense 4:58 7:58 16:87 23:23 29:111
~ensi 3:34 23:34 27:34
~enso 5:75
~enst 0:28 1:28 15:28 19:64 24:64
~ente 7:32 18:32 29:69 30:32
~entf 6:66 8:29 22:96 30:29
~enti 5:104
~entl 23:104
~ento 0:75
~entr 2:68 16:30 21:68 30:30
~ents 3:30 10:68 17:30 20:30 26:30
~entu 17:75
~entw 4:33 24:71
~entü 18:37
~enue 18:36 23:36
~enun 25:75
~enut 25:75
~enwa 11:37
~enwe 6:37
~enwu 13:37
~enöl 9:37
~eoba 8:73
~eome 22:75
~eone 17:37
~eors 8:37
~eosp 6:37
~epag 25:104
~epai 30:37
~epar 1:122 2:30 30:30
~epen 23:37
~epet 2:36 3:36
~epfa 26:37
~epla 0:32 9:32 22:100
~epor 29:37
~epot 0:104
~eppe 12:36 26:36
~epth 5:36 22:36
~epti 24:37
~epun 4:37
~epäc 28:37
~equa 12:73 17:34
~eque 6:155 12:64
~equi 17:34 19:34 29:34
~eraf 5:37
~erai 9:37
~eral 6:37
~eram 11:170
~eras 22:37
~erat 13:66 14:96 22:29 26:29
~erau 16:34 23:34 30:34
~erbe 2:26 11:26 14:26 16:26 17:61 27:26 29:90
~erbi 1:28 6:28 30:28 32:26
~erbl 6:37
~erbs 0:69 29:100
~erbu 17:144
~erca 14:37
~erci 1:37
~ercu 3:37
~erda 26:37
~erde 0:34 5:34 11:34
~erdi 0:37
~erdü 26:37
~ered 25:36
~eref 25:37
~erei 2:66 4:29 11:29 19:29 26:66
~erem 23:37
~erer 28:37
~eres 10:37
~erex 5:37
~erfa 1:32 25:100
~erfe 13:37
~erfi 31:37
~erfl 25:71 30:71
~erfo 16:98 17:98
~erfr 25:37
~erfä 0:37
~erfü 19:37
~erga 4:34 6:34 29:34
~erge 2:69 28:100
~ergr 5:98 12:68 22:30
~ergt 28:37
~ergä 6:37
~erha 16:36 18:36
~erhe 22:75
~erhi 11:66 13:29 15:29 24:66 30:29
~erho 2:36 21:36
~eria 22:37
~eric 14:36 26:36
~erif 25:37
~erig 16:37
~erin 0:94 17:64 22:64 27:28
~erio 18:104
~eris 31:37
~erka 23:104
~erkb 30:73
~erke 2:27 7:27 8:92 24:27 27:27 29:27
~erkl 4:34 20:34
~erks 30:36
~erkz 30:37
~erla 18:73
~erle 23:144
~erli 9:37
~erly 26:37
~erma 29:75
~erme 2:34 12:34 13:34
~ermi 16:55 18:171 19:55
~erna 23:30 27:30 28:98
~ernb 8:75
~ernd 21:37
~erne 2:89 6:60 8:60 22:60 30:24
~erni 7:30 14:30 28:98
~ernk 2:75
~erno 10:36 19:36
~ernp 2:75
~erns 2:36 8:36
~ernt 0:37
~ernu 8:36 22:36
~ernw 8:37
~erob 20:98 25:30
~eroi 8:104
~erpa 1:73 2:34
~erpf 0:104
~erpl 1:37
~erpo 21:75
~erpr 14:75
~erra 4:96 5:29 9:96
~erre 1:34 23:73
~errh 30:37
~erri 2:36
~erro 24:75
~ersa 14:69 26:69
~erse 3:90 8:26 22:26 23:26 29:61
~ersi 2:33 25:102
~erso 5:33 13:33 20:33
~ersp 1:138 10:28 22:64
~ersu 8:37
~erte 1:28 2:28 7:28 19:28 21:64 26:28
~erti 0:33 23:102
~ertr 0:30 23:98
~ertu 5:102 23:33
~erty 18:75
~erun 0:21 1:55 16:55 22:55 24:21 28:55
~erva 1:34 27:73
~erve 1:73 8:34
~ervi 1:166 12:26 23:26
~erwa 0:29 5:66 10:96 11:29
~erwe 26:30 28:142
~erwi 5:37
~erwü 22:37
~eryo 17:36 19:36
~eryt 2:36 24:36
~eryw 11:37
~erzi 11:37
~erzä 4:126
~erän 5:34 10:73
~erät 25:37
~eräu 12:104
~eröf 23:71 31:71
~erüc 20:37
~esan 3:37
~esba 25:104
~esca 8:37
~esce 28:75
~esch 4:66 11:29 19:66 21:66
~esco 8:33 32:1
~esem 5:33 12:33 15:33
~esen 2:34 3:34 29:34
~eser 1:170 24:28
~eses 29:37
~eset 17:104
~esha 0:34 4:34 29:34
~esic 13:124 18:32
~esig 25:102
~esko 8:142
~esli 13:37
~eslo 19:37
~espi 7:37
~espl 19:37
~espo 24:36 25:36
~essa 24:37
~essb 31:37
~esse 2:107 4:21 16:55 26:84 27:21 29:21
~essi 2:27 12:27 16:92 18:27 20:27 25:27
~essm 31:37
~esso 2:30 20:98
~essp 10:34 31:73
~essu 9:37
~esta 25:73 27:34
~este 8:24 10:24 15:24 20:24 24:60 26:89
~esti 8:24 11:24 15:24 16:60 23:112 29:24
~estl 20:37
~esto 19:36 28:36
~estr 16:75
~ests 24:126
~estu 16:102
~esuc 17:36 25:36
~esum 17:36 27:36
~esun 2:75
~etab 0:32 1:32 26:100
~etai 2:37
~etan 10:37
~etch 15:73
~etec 17:73 20:34
~eten 7:61 8:134 9:26 18:26
~eteo 8:37
~eter 18:23 24:58 27:175 28:23
~ethe 29:33 32:1
~etho 24:75
~etin 16:37
~etit 2:34 3:34 27:34
~eton 21:37
~etra 10:37
~etre 10:75
~etri 22:37
~etry 22:37
~etsc 9:36 23:36
~ette 9:137 14:50 25:50 26:50 30:78
~etti 2:69 14:32 21:32 27:32
~ettk 27:37
~etts 31:37
~etup 19:37
~etur 1:34
~etus 22:75
~etwa 24:37
~etwe 6:111 12:58 17:23 21:58 25:23 29:23
~etze 17:64 22:28 29:64 31:28
~etzl 0:37
~etzt 4:75
~etzu 13:33 17:71 29:33
~euch 0:21 7:21 8:107 13:144 14:21
~euer 0:36
~eund 25:37
~euni 21:37
~euri 16:37
~euse 26:37
~eute 4:28 14:64 17:64
~euts 29:37
~eutu 29:36
~evab 4:36 21:36
~evat 28:37
~evea 4:75
~evel 10:32 12:100 24:32
~even 2:32 13:69 14:32
~ever 2:27 6:27 10:27 12:63 17:63 19:27 24:27
~evie 2:36
~evis 2:126
~ewar 11:37
~eway 9:36 18:36
~eweg 4:58 5:58 21:175
~ewel 20:37
~ewer 17:160
~ewhe 28:37
~ewic 4:36 21:36
~ewin 15:98 31:68
~ewit 14:37
~ewor 2:126
~ewpo 28:37
~ewäs 0:37
~ewöl 14:37
~ewün 16:37
~exac 3:37
~exam 2:104
~exce 24:37
~expe 24:37
~expl 22:124
~expo 5:104
~expr 1:98 16:98
~extb 2:37
~exte 18:102
~extr 17:33 19:102
~extu 22:75
~eyfr 21:172
~eyin 22:37
~ezei 10:66 21:120
~ezep 26:37
~ezes 24:37
~ezia 22:37
~eßen 0:75
~fabr 15:124 18:32
~face 5:28 11:28 25:118 30:28
~fach 7:33 18:33 25:33
~faci 16:75
~fact 2:33 18:102
~fade 6:32 15:100 28:32
~fahr 1:169 5:13 9:144 18:13
~fain 12:37
~fall 0:30 1:30 7:68 8:30 10:30
~fals 3:34 5:34
~fang 6:73 20:34
~fann 26:104
~farb 13:73 25:34
~fart 10:75
~fash 20:37
~fass 6:37
~fast 3:36 15:36
~faul 0:37
~fbah 8:37
~fbau 25:37
~fect 10:32 22:69
~fede 21:37
~feel 21:37
~feff 26:37
~fehl 0:26 1:26 24:179
~feif 12:37
~fein 6:34 15:34
~fekt 6:32 22:100
~feld 31:37
~felg 9:37
~fenb 11:37
~fenk 22:37
~fens 0:32 1:32 19:32 24:32
~fent 5:98 23:98
~fere 1:28 3:28 11:28 12:28 25:28 29:94
~ferf 31:37
~feri 27:36
~fern 6:63 8:27 11:63 22:92 30:27
~fers 10:36 11:36
~fert 0:33 23:102
~ferw 11:37
~fest 11:28 15:28 20:28 23:118 28:28
~feuc 0:34 7:34 14:34
~ffec 10:32 22:69
~ffee 32:3
~ffek 6:32 22:100
~ffen 23:102 27:33
~ffer 1:28 3:28 12:28 25:28 26:28 29:94
~ffic 23:37
~ffin 7:75
~ffix 29:37
~ffka 15:75
~ffle 12:75
~ffne 24:100
~ffnu 31:75
~ffsh 10:37
~ffus 13:104
~fgab 2:75
~fgeh 7:71 15:33
~fhel 13:75
~fhän 24:75
~fhör 12:37
~fice 23:37
~fier 5:36
~figu 4:120 20:50 21:101 31:151
~film 6:20 18:125 22:20 23:142
~fina 2:98 4:30 20:30 28:30
~find 1:29 18:29 23:66 24:29 25:29
~fing 7:37
~fini 19:34 23:34 27:34
~fins 7:75
~firi 11:104
~firs 3:28 6:28 15:28 16:28 17:28 27:64
~fisc 10:37
~fits 20:37
~fitt 20:124
~fkan 15:75
~fkla 14:37
~flac 10:37
~flan 0:172
~flas 2:120 4:96
~flec 0:28 13:170
~fled 12:75
~flek 13:104
~flic 4:36 9:36
~flik 4:104
~floa 21:37
~floo 10:34 28:34 30:34
~flou 7:75
~flow 0:37
~fluf 7:37
~flus 32:19
~fläc 25:100 30:69
~flüg 31:37
~flüs 21:75
~fnah 5:112 12:112 18:24 19:24
~fneh 12:37
~fnen 24:104
~fnun 31:75
~foca 5:37
~focu 5:104
~foku 5:37
~folg 3:71 6:33 21:33
~foli 0:37
~foll 3:37
~font 25:75
~foot 6:69 20:32 22:32
~forc 16:34 31:73
~forg 2:75
~fort 25:36 27:36
~foto 5:73
~fpfl 0:37
~frai 3:160
~fram 5:28 21:170
~fran 15:71 29:71
~fray 15:75
~free 5:33 24:102
~frei 2:30 14:30 19:30 22:68 25:30
~fren 29:73
~freq 12:75
~freu 25:37
~frin 22:75
~fris 19:37
~fron 5:36 9:36
~fros 0:34 14:73
~früh 19:36
~fsch 27:37
~fsho 10:37
~fste 5:37
~fsti 28:126
~ftap 17:37
~ftar 25:75
~ftbl 11:37
~ftbo 13:37
~ften 9:32 13:124
~ftfe 14:37
~ftgr 25:37
~ftin 9:75
~ftov 26:160
~ftpu 9:37
~ftra 27:75
~ftri 16:37
~ftwa 6:33 24:102
~func 24:37
~fung 2:179
~funk 4:28 8:64 22:28 24:118
~furn 30:75
~fuse 7:34 13:73
~fuso 13:37
~fwär 27:37
~fzei 27:37
~fäde 15:37
~fähr 1:75
~fäll 7:37
~fäng 27:37
~färb 0:37
~fügb 19:37
~füge 6:37
~fühl 16:37
~führ 16:32 23:69 28:69
~gabe 2:71 15:33 17:33
~gain 7:33 9:33 10:33 27:33
~gala 8:144
~gamb 31:37
~game 31:75
~gang 4:32 6:32 18:32 21:32 29:32
~gani 17:36
~ganz 2:34 19:34 31:34
~gard 0:87 20:87 32:32
~garl 26:75
~garm 20:75
~gart 0:68 21:30
~gast 1:37
~gate 25:71 29:71
~gati 25:102 29:33
~gaus 1:37
~gazi 8:37
~gbar 19:37
~gear 9:104
~gebr 11:37
~gebä 7:34 18:73
~gedä 2:75
~geei 15:34 18:73
~gefa 7:37
~gefo 11:37
~gefr 15:37
~gefü 16:37
~gege 13:96 31:66
~gegn 31:104
~geha 10:37
~gehe 7:34
~geht 7:36 15:36
~gehö 17:37
~gele 13:73 21:34
~gelm 29:37
~geln 15:37
~gelu 13:75
~gelä 18:104
~gema 11:37
~geme 32:3
~gemü 0:36 26:36
~genc 17:37
~gend 28:37
~gene 12:27 18:168
~genf 19:37
~genh 4:36 29:36
~genl 13:75
~gens 14:104
~gent 17:73 18:34
~geom 22:75
~gepä 28:37
~gera 26:36
~gere 17:36 27:36
~geri 26:37
~germ 29:75
~gern 4:36
~gerä 12:102 25:33
~gesa 3:37
~gesc 4:73 21:34
""",
"""
~gesi 13:126
~gesl 13:37
~gesp 19:37
~gess 2:75
~gest 16:136 25:63 28:27
~gesu 17:37
~geta 0:33 26:102
~geth 32:3
~getr 10:37
~gett 2:71 14:33 27:33
~gewi 14:33 21:33 31:71
~gewü 16:37
~geze 10:66 21:120
~gfah 1:37
~gfol 3:37
~ggen 24:32 27:124
~gger 0:37
~ggin 21:61 24:90 27:114
~ggio 3:75
~ggru 4:37
~ggrü 4:37
~ghcu 6:37
~ghli 13:75
~ghtf 8:37
~ghti 13:33 32:1
~ghtl 21:37
~ghtn 13:73 14:34
~ghts 13:73 23:34
~giea 16:37
~gier 24:73 29:34
~gieß 0:75
~gige 3:73 28:34
~ging 3:19 5:52 9:19 16:52 21:52 24:81 27:104
~ginn 4:32 19:69 27:69
~gion 1:75
~gios 3:75
~gipf 28:102
~giss 16:37
~gita 3:29 22:157
~gkei 0:33 13:33 14:33 21:33
~glan 13:102 25:33
~glar 13:104
~glas 11:140 13:66
~glat 30:126
~glau 4:30 16:98 21:30 22:30
~glaz 11:160
~glei 1:90 3:26 13:90 26:26 29:26
~gler 2:37
~glic 10:33 22:71 28:33
~glis 29:142
~gloo 3:75
~gläs 13:37
~gnen 0:36 14:36
~gner 31:104
~gnet 0:30 15:30 18:68 30:30
~gnme 25:37
~goni 4:144
~gori 24:75
~gpfl 0:37
~gpun 22:37
~graf 5:33 25:71
~grai 5:104
~gram 6:15 24:182 29:117
~gran 18:37
~grap 5:69 19:32 25:32
~grea 9:75
~gred 26:37
~gree 22:172
~grou 5:66 12:96 17:29 22:29
~grow 0:37
~groß 23:37
~gruh 7:37
~grun 4:29 5:96 12:66 22:29
~grup 25:37
~größ 25:34
~grün 4:37
~gsab 21:104
~gsbo 4:37
~gsch 6:36 13:36
~gsfl 31:37
~gsli 17:37
~gspf 21:37
~gsph 21:37
~gsse 6:37
~gsst 2:75
~gste 13:37
~gsvo 2:37
~gton 1:37
~gtou 28:37
~guag 29:36
~gues 4:37
~guid 16:75
~guit 3:75
~gula 29:126
~gume 16:37
~gung 18:169 21:156
~gure 4:68 31:122
~gust 8:37
~gwri 3:37
~gzeu 3:37
~gäng 3:102 6:33
~hach 24:24 31:164
~hade 22:122 31:68
~hado 4:28 13:170
~hafe 18:37
~haff 1:34 27:34 28:34
~haft 14:36 16:36
~hage 14:37
~hain 9:160
~hair 30:144
~hake 9:37
~halb 0:36 29:36
~hale 11:104
~hall 10:33 12:71 18:33
~hamm 30:75
~hanc 14:37
~hand 4:22 9:57 11:128 17:57 25:57
~hang 1:24 5:60 9:24 14:24 16:24 19:24 29:24
~hank 17:37
~hapi 11:37
~happ 19:36
~hara 4:100 20:32 21:32
~harb 19:37
~harf 5:102 26:33
~harm 3:104
~harp 5:104
~hars 13:37
~hart 7:69 13:100
~harv 0:37
~hase 21:37
~hatt 13:160
~haue 14:34 23:73
~hauf 5:75
~haup 1:26 4:61 17:114 18:26 20:26
~haus 2:28 12:28 16:64 17:64 18:28 20:28
~hbac 4:104
~hbar 4:36 23:36
~hbea 6:36 12:36
~hbeg 19:75
~hbra 11:37
~hbre 31:37
~hbuc 4:136 32:9
~hcar 2:126
~hcut 6:37
~head 1:24 12:132 17:112 23:24
~heal 0:37
~hear 12:22 16:185
~heat 23:144
~heav 14:71 21:71
~hebe 24:75
~heck 31:71
~hedu 19:193
~heel 9:138 11:94
~heet 3:36 19:36
~heib 11:75
~hein 8:33 13:33 14:33 19:33
~heir 16:75
~heit 4:32 22:69 25:32 29:32
~held 4:37
~hell 10:69 13:100
~helm 9:73
~heln 10:37
~henb 21:37
~hend 4:69 9:32 18:69
~hene 14:75
~henk 11:75
~henm 28:37
~henp 2:75
~hent 21:75
~henw 11:37
~hera 16:34 23:34 30:34
~herb 0:73 11:34
~herh 22:75
~hern 12:69 15:32 24:69
~hers 14:75
~heru 0:37
~hese 6:36 29:36
~hess 31:138
~heth 29:37
~heut 14:73
~hfas 6:37
~hfig 31:75
~hgen 18:144
~hhal 12:71 27:71
~hhol 2:37
~hick 26:36 30:36
~hieb 6:69 19:100
~hied 29:37
~hier 22:75
~hift 9:73 14:34
~high 13:75
~hiki 28:144
~hild 17:36
~hile 5:29 7:29 11:29 24:29
~hilf 2:34 12:34
~hill 9:104
~himm 8:181 22:27
~hind 3:27 5:27 11:63 13:27 15:27 24:63 30:27
~hine 5:32 8:32 14:69 15:32
~hing 2:64 10:28 20:64 24:28 29:28 30:28
~hint 5:63 9:116 12:63 22:27
~hion 20:37
~hirm 14:153 25:92
~hirt 20:34
~hisk 7:37
~hkul 18:37
~hlaf 28:37
~hlag 3:32 13:32 14:32 31:69
~hlap 0:75
~hlbe 30:37
~hlec 25:37
~hlei 21:28 24:94 30:118
~hlen 0:30 4:68 8:30 11:30 17:30
~hler 4:26 24:179 30:26
~hleu 21:37
~hlic 13:37
~hlie 24:37
~hlig 13:75
~hlun 4:37
~hlus 1:112 4:24 5:60 15:89 19:24
~hlze 26:75
~hläu 9:37
~hlüs 21:126
~hmap 22:37
~hmas 15:37
~hmat 31:37
~hmec 26:37
~hmen 1:28 5:28 12:28 14:64 17:28 18:28 19:28
~hmig 18:172
~hmov 22:37
~hmuc 20:37
~hmus 3:34 16:34 24:34
~hmäß 3:33 13:102
~hnba 15:37
~hnee 14:75
~hnei 6:71 15:33 30:33
~hnel 28:37
~hnet 21:126
~hnfa 1:37
~hnho 1:68 18:30
~hnik 22:37
~hnit 5:23 6:162 15:23
~hnst 1:75
~hnun 21:34
~hnup 8:37
~hobe 30:37
~hoch 10:34 20:73
~hode 24:37
~hods 24:37
~hoes 20:71 27:33
~hole 2:98 18:30
~holu 21:37
~holz 30:124
~home 2:69 25:100
~hone 12:179
~hoos 17:34 20:34 27:34
~hoot 8:21 18:127 19:158
~hord 3:104
~hore 10:144
~hort 6:82 17:82 18:142 23:20
~horu 3:126
~hote 32:3
~hoto 5:122 19:30
~hots 5:34 6:73
~hour 19:37
~hous 0:34 18:73
~hout 0:27 2:27 3:27 5:27 6:63 13:27 27:27
~howc 23:37
~howe 14:75
~hown 23:75
~howr 17:75
~hpau 12:37
~hpla 18:57 19:109 30:85 32:1
~hpul 12:37
~hras 29:37
~hrau 30:126
~hrea 15:124 31:32
~hree 2:37
~hrei 4:75
~hren 7:30 9:30 16:68 23:30
~hrer 20:33 27:33 29:33 30:33
~hrga 1:37
~hrif 25:144
~hrin 11:37
~hrit 21:36 27:36
~hrka 1:75
~hrou 8:33 15:33 16:71
~hrpl 1:37
~hrra 9:166
~hrst 0:37
~hrta 28:37
~hrts 1:37
~hrtä 28:37
~hrum 11:37
~hrun 23:37
~hrwu 3:75
~hrza 29:75
~hrüh 11:37
~hsch 11:36 19:36
~hsel 0:32 6:69 9:32 14:32
~hsin 3:37
~hslu 3:37
~hspi 31:37
~hste 2:66 7:66 10:29 28:29
~hstr 8:37
~htag 19:157
~htau 5:37
~htba 6:37
~htel 24:37
~hten 8:125 13:54 15:20 16:20 18:20 28:82
~hter 25:37
~htes 31:37
~htet 13:75
~htfa 8:37
~hthi 8:104
~htig 0:28 1:64 9:28 14:28 16:28 18:28
~htim 14:37
~htin 13:33 32:1
~htja 8:37
~htle 21:37
~htli 25:104
~htlo 6:37
~htne 13:75
~htni 2:73 14:34
~hton 11:37
~htpu 8:37
~htqu 13:75
~hträ 22:75
~htse 13:37
~htsp 28:37
~htun 5:28 11:28 13:64 25:28
~huhe 20:71 27:33
~hule 2:37
~humi 14:37
~hund 14:34 27:34
~hung 23:104
~hurk 4:37
~hutt 5:75
~hvol 4:37
~hvor 19:37
~hwas 10:37
~hwen 5:37
~hwer 28:37
~hwie 16:37
~hwin 10:33 21:33 22:71
~hwoc 19:37
~hwom 5:75
~hwun 21:37
~hyth 3:142 16:30
~hzei 19:32 20:69 26:32
~hzug 31:37
~häng 0:69 24:100
~härf 5:140 26:66
~höch 10:37
~höhe 28:37
~höre 12:102 17:33
~hüpf 21:75
~hüss 11:37
~hütt 28:104
~hütz 31:37
~iabl 24:75
~iage 0:36 1:36
~iale 22:33 29:71
~ialo 4:138
~iano 3:34
~iate 24:37
~iati 29:37
~iben 4:37
~ibil 25:37
~ible 6:69 8:32 18:32 27:32
~ibut 23:104
~ical 3:32 23:100 29:32
~ican 17:75
~icat 20:34 24:73
~icen 23:75
~ices 12:34 23:34 26:34
~ichl 13:37
~ichm 3:33 13:102
~ichn 21:144
~ichu 23:104
~icke 1:116 9:27 14:27 23:27 26:27 30:27
~ickf 21:37
~ickl 4:34 24:73
~ickt 22:37
~icky 7:75
~icle 22:102 29:33
~icon 25:37
~icro 12:100
~ictu 5:102 6:33
~icyc 9:69
~idal 10:37
~idan 16:37
~idat 17:75
~iddl 7:73 31:34
~idea 5:37
~iden 2:27 6:63 8:27 13:27 15:27 16:27 30:27
~ideo 6:71 17:71
~ider 5:68 20:68 23:68
~ides 10:122 11:30
~idin 9:37
~idit 14:37
~idun 20:126
~iean 16:37
~iebe 6:63 14:27 19:92 26:92
~iece 30:29 31:157
~iede 0:27 2:27 6:27 14:27 15:27 21:27 27:27 30:63
~iedt 3:37
~iefe 5:100 22:32 28:32
~iege 2:29 10:29 13:96 30:29
~iehb 4:37
~iehe 14:24 19:24 20:89 31:149
~ieht 6:27 10:116 11:27 20:63
~iele 3:24 8:24 16:60 17:112 20:24 21:24 27:24
~ielg 25:37
~ielw 16:37
~ienc 4:32 12:32 23:100
~ient 13:36 26:36
~ienu 25:75
~ieri 16:37
~iert 1:27 9:63 17:27 21:63 23:27 24:63
~ieru 1:68 16:68 22:30 24:30
~iese 3:64 5:28 12:28 15:28 24:28 29:28
~ieso 11:71 15:33 27:33
~iete 18:36
~iets 9:37
~ieva 4:36 21:36
~iewp 28:37
~ieße 0:75
~ießt 24:37
~ifen 8:26 9:61 12:26 23:26 24:26 30:114
~iffe 1:29 3:29 12:29 25:29 29:96
~ifft 3:37
~iffu 13:104
~ifta 25:75
~iftg 25:37
~ifti 9:75
~ifts 14:37
~igat 25:144
~igen 1:85 11:22 12:22 16:57 18:22 23:85 27:22
~iges 3:36 13:36
~igge 0:37
~iggi 21:75
~ighl 13:75
~igit 22:160
~igke 0:33 13:33 14:33 21:33
~igle 2:37
~igne 0:66 15:29 18:66 30:29
~ignm 25:37
~igru 7:37
~igsf 31:37
~igun 18:181 21:27
~igur 4:120 20:50 21:101 31:151
~ihei 25:37
~ihen 23:37
~ikar 2:37
~ikel 22:73 29:34
~ikin 28:144
~ikro 12:140
~ikum 23:104
~ilab 19:37
~ilar 29:37
~ilca 1:37
~ilch 8:37
~ilda 5:37
~ilde 5:90 21:151 26:26
~ildf 21:37
~ildi 18:75
~ildm 22:37
~ildr 5:37
~ilds 6:33 25:102
~ilen 2:32 6:32 16:32 19:32 28:32
~iler 24:126
~iles 19:34 27:73
~ilft 2:34 12:34
~ilge 25:37
~ilit 19:32 25:124
~iliz 0:37
~illa 4:102 20:33
~ille 9:33 13:33 26:71
~illu 13:75
~ilme 18:36 23:36
~ilmi 18:120 22:29
~ilmm 23:37
~ilmr 23:37
~ilms 6:36 23:36
~ilmv 23:104
~ilom 27:160
~ilor 15:75
~ilti 0:37
~ilvo 20:37
~ilwa 1:37
~imal 10:104
~imar 25:37
~imat 21:199 32:11
~imbs 9:37
~imel 6:157
~imen 0:37
~imes 19:75
~imet 1:37
~imie 21:126
~imik 16:75
~imil 29:37
~imin 19:36 21:36
~immi 6:73
~impr 4:29 16:96 25:66 27:29
~imul 22:104
~inag 0:37
~inal 2:98 4:30 20:30 28:30
~inan 6:33 13:33
~inat 13:69 29:32
~inba 27:37
~inci 4:28 16:28 17:118 19:64
~incl 17:36 20:36
~inco 14:37
~indi 14:34 21:34 23:34
~indo 1:34 24:73
~indu 1:37
~ined 16:75
~inei 6:37
~ines 4:29 12:29 19:66 30:29
~infa 7:33 18:33 25:33
~infl 32:19
~info 2:37
~ingi 3:37
~ingp 22:37
~ingr 26:37
~ings 0:136 23:27 29:63
~ingt 1:28 9:94 12:64 14:28 29:28
~ingu 11:36 29:36
~ingä 3:104
~inha 7:37
~inho 18:37
~inie 10:32 22:69 23:32
~inin 15:29 27:140
~inis 19:34 23:34 27:34
~inka 11:37
~inke 5:37
~inkl 8:37
~inla 17:75
~inne 4:21 7:21 17:21 18:21 24:21 26:127 27:55 31:55
~inni 11:37
~innv 27:37
~innä 15:75
~inoc 8:37
~inos 23:144
~inpa 14:37
~inpl 19:37
~inpr 2:75
~inre 23:37
~insa 32:3
~insc 6:37
~inse 5:36 13:36
~insi 18:75
~insp 18:37
~inst 3:27 6:92 9:27 13:27 26:27 30:27
~insz 16:104
~inta 27:75
~into 26:37
~intr 4:36 6:36
~ints 21:75
~inui 20:37
~inuo 21:37
~inut 1:73 21:34
~inwa 23:104
~inwe 13:37
~inza 29:37
~inze 21:104
~iona 1:71 16:33 23:33
~ione 16:36
~ioni 17:37
~ipal 19:75
~ipfe 28:102
~ipod 5:37
~ippe 15:126
~ippi 12:37
~irec 0:26 16:151
~ired 19:37
~irek 24:37
~ires 20:34 22:73
~irin 11:104
~irke 16:36 20:36
~irkt 5:34 21:34 25:34
~irme 25:37
~iron 15:37
~irre 29:104
~irst 3:28 6:28 15:28 16:28 17:28 27:64
~isap 10:36 22:36
~isat 16:104
~isco 4:37
~isen 8:37
~ises 10:32 12:32 14:32 18:69
~ishe 23:37
~ishi 30:37
~isho 31:104
~isib 6:73 8:34
~isie 17:36
~isin 3:34 4:34 7:34
~isio 2:126
~isit 25:75
~isle 1:37
""",
"""
~ispo 19:37
~isqu 11:37
~isse 1:63 2:27 11:63 16:27 18:63 30:27
~issi 18:100 23:69
~isso 6:37
~issu 18:37
~ista 8:30 27:122
~iste 6:26 12:26 17:61 19:26 20:26 22:61 30:26
~isti 22:75
~isto 12:37
~istr 23:104
~isua 22:37
~isue 22:37
~isun 16:126
~itag 2:34 14:34 19:34
~ital 22:160
~itar 3:104
~itbe 19:37
~itch 15:102 23:33
~ited 22:75
~iter 1:29 3:66 8:66 17:29 19:29
~ites 10:36 18:36
~itfe 19:37
~itfo 29:75
~ithm 24:75
~itho 0:27 2:27 3:27 5:27 6:63 13:27 27:27
~itig 13:36
~itin 4:30 6:30 22:122
~itio 2:15 6:117 17:172 19:15 27:97
~itiv 3:37
~itle 6:37
~itne 14:75
~itor 6:34 25:73
~itpl 19:75
~itsi 3:75
~itss 20:71 22:71
~itsu 3:37
~itte 6:63 7:63 14:27 16:27 27:27 31:27
~ittf 6:37
~itti 20:124
~ittl 16:37
~ittm 15:37
~ittp 6:75
~itts 6:37
~itun 2:34 6:34 19:34
~itur 3:34 30:73
~itwi 5:37
~itze 9:37
~itzp 1:75
~ival 1:64 4:28 19:28 23:118
~ivat 18:75
~iver 2:29 8:66 16:96
~ives 4:36 19:36
~ivew 18:37
~ivsu 18:37
~ixer 12:37
~izat 2:37
~izen 2:73 30:34
~izer 0:34 12:73
~izzl 14:37
~ißve 15:104
~jack 14:28 20:118
~jahr 8:37
~ject 5:29 13:66 22:66 29:66
~jede 5:34 9:34 12:34
~jekt 5:69 22:69 29:32
~jewe 20:37
~jogg 27:181
~join 21:75
~jour 1:36 4:36
~juga 29:104
~jugi 29:37
~jump 6:37
~jung 0:37
~jupi 8:75
~just 5:71
~kabe 2:34 22:73
~kage 11:37
~kale 19:37
~kame 5:94 16:64 22:28
~kamp 27:37
~kant 13:34 15:73
~kart 1:66 2:96 22:29 28:29
~katz 21:36
~kauf 1:33 23:102
~kban 30:73
~kben 30:37
~kble 4:102 7:33
~kdro 18:36 22:36
~keep 7:34 11:34 15:34
~keim 0:37
~kein 27:37
~keit 0:30 13:30 14:30 19:30 21:30 25:30
~keks 7:37
~kele 21:75
~keln 5:34 8:73
~kelt 5:34 30:73
~kend 14:36
~kene 10:37
~kenn 7:32 8:100 24:32
~kera 11:144
~kere 15:37
~kers 27:37
~kery 11:36
~kete 8:37
~kets 1:36 23:36
~kett 9:160
~keyf 21:172
~keyi 22:37
~kfig 21:37
~kfor 7:37
~kgro 5:66 12:96 17:29 22:29
~kier 19:34 20:34 30:34
~kies 7:34 14:73
~kill 26:75
~kilo 27:160
~kino 23:144
~kkin 28:75
~kkor 3:126
~klan 3:36 12:36
~klap 9:37
~klar 14:37
~klas 24:37
~klau 2:144
~klav 3:98
~klei 3:54 8:20 20:181 25:54
~klen 13:37
~kler 6:36 24:36
~klig 13:37
~klin 8:30 12:68 29:98
~klun 4:36 24:36
~klär 4:36
~kmat 31:75
~knac 9:73 12:34
~knea 7:75
~knen 11:126
~knes 5:37
~knet 0:34 7:73
~knig 31:104
~knis 12:37
~knob 26:75
~knop 15:75
~knos 0:37
~koch 26:104
~kofe 7:37
~komb 22:73
~kome 8:37
~komp 0:32 3:69 17:32 28:32
~kond 27:104
~konf 4:104
~konj 29:37
~kont 13:36
~konz 2:75
~koor 23:37
~kopf 3:36 12:36
~kopi 22:37
~kora 10:37
~kord 3:126
~kost 20:162 32:18
~kout 2:34 27:34 28:34
~kpac 28:37
~kplä 18:37
~kpul 7:37
~krat 30:75
~krei 8:37
~krie 2:34 13:34 30:34
~krof 12:122
~krum 7:37
~krus 7:75
~kräu 0:73
~ksac 28:124
~ksto 4:37
~kstü 30:37
~ktec 22:37
~kten 22:75
~ktio 4:30 19:30 24:122
~ktiv 5:71 22:33 29:33
~ktob 28:37
~ktor 13:104
~ktue 1:36 19:36
~ktur 24:37
~kuch 7:104
~kuli 18:75
~kund 6:37
~kunf 1:75
~kuns 13:37
~kurv 21:37
~kurz 17:36 27:36
~kwei 10:37
~kyli 22:37
~kzei 7:37
~kzen 29:75
~kzeu 30:37
~köni 31:181
~körn 5:75
~körp 8:73 16:34
~kühl 11:37
~kümm 23:37
~künd 23:37
~kürz 6:104
~küst 10:144
~labi 19:37
~lace 9:32 13:32 22:100
~lach 10:37
~lack 2:36 30:36
~lade 17:36 18:36
~ladu 17:37
~lafe 28:37
~lage 31:71
~lags 13:37
~lagz 3:37
~lain 4:98 11:30 20:30
~lamp 13:104
~lanc 25:33 32:1
~land 18:30 21:30 23:122
~lane 8:173 19:57 30:22
~lang 3:23 4:23 7:58 12:23 26:23 29:23 32:18
~lank 2:71 30:71
~lann 19:37
~lant 0:102
~lanu 19:37
~lanz 0:166 13:90
~lapp 0:73 9:34
~laps 7:71 11:71
~lare 13:102 14:33
~lars 8:37
~lary 2:36
~lase 11:37
~lash 2:120 4:96
~lasi 11:37
~lass 2:23 13:58 18:23 21:23 22:58 24:58
~last 9:34 15:73
~lasu 11:126
~late 29:37
~latf 1:73 23:34
~lati 8:29 21:66 22:96 29:29
~latt 3:28 9:28 23:28 30:138
~latz 1:96 15:29 18:66
~laub 4:29 16:96 18:29 21:29 22:29
~lauc 26:75
~lauf 8:21 19:21 21:107 27:144
~laun 23:36 24:36
~laus 2:142
~laut 12:75
~lavi 3:98
~laxi 8:37
~laxy 8:126
~layb 12:37
~laye 1:73 19:34
~layo 25:144
~lays 1:37
~laze 11:144
~lazi 11:37
~lbac 17:37
~lbah 1:37
~lbei 30:37
~lbil 21:144
~lcar 1:37
~lchs 8:37
~lcod 24:37
~lcon 0:75
~ldau 5:37
~lden 4:37
~lder 5:84 20:84 21:144 26:21 31:21
~ldet 24:37
~ldfo 21:37
~ldin 18:75
~ldmo 22:37
~ldra 5:37
~ldsc 6:33 25:102
~lear 2:30 4:30 14:98
~leas 23:160
~leav 0:69 7:32 13:32 25:32
~leba 9:75
~lech 7:33 12:71 25:33
~leck 0:37
~lect 2:85 13:160 17:22 29:22
~leed 1:37
~leer 18:37
~leff 22:37
~left 26:160
~lega 31:104
~lege 2:37
~leib 3:33 7:71 14:33
~leic 3:28 13:94 25:28 26:28 29:28
~leid 20:191
~leif 21:28 24:94 30:118
~leih 23:144
~lein 3:61 8:26 15:26 23:90 25:61
~leis 1:98 6:30 12:30 30:30
~leit 3:36 16:36
~lekt 13:102 29:33
~lema 31:37
~lena 16:37
~lenc 6:37
~lend 4:87 5:58 6:58 13:23 19:111
~leng 5:36 13:36
~lenk 9:73 21:34
~lens 19:37
~lent 16:32 17:124
~leri 17:75
~lerk 20:37
~lern 2:179 16:61
~lesb 25:104
~lesc 8:33 32:1
~lese 2:37
~lesk 8:142
~less 2:33 21:33
~lest 8:36 19:36
~lesu 2:75
~leto 21:37
~lett 21:34 25:73
~letz 4:75
~leuc 8:112 13:149
~leun 21:37
~leur 9:37
~leut 17:75
~leva 28:37
~leve 10:33 12:102
~lewa 9:37
~lfta 17:37
~lgen 10:37
~lger 25:37
~lgor 24:75
~lgru 25:37
~lhaf 14:37
~liag 0:37
~lica 17:69 20:32 24:69
~lice 6:71 23:71
~lick 9:33 16:33 24:71
~lict 4:37
~lide 21:37
~lieb 14:37
~lied 3:37
~lier 9:33 11:33 19:33 22:33
~liev 4:36 21:36
~ließ 24:37
~ligh 0:17 5:50 8:50 13:164 14:17 21:17
~ligk 13:37
~lign 25:37
~like 29:37
~likt 4:104
~liku 23:104
~limb 9:32 28:124
~lina 29:37
~line 4:18 6:138 10:51 12:18 15:18 19:79 22:18
~lini 10:36 15:36
~lins 5:37
~linz 21:75
~lipp 12:36 15:36
~lips 6:144
~lisc 29:102
~lish 29:73 30:34
~liss 18:75
~list 17:122 22:68
~lite 8:37
~lity 19:32 25:124
~litz 14:37
~live 16:102
~lize 0:34 12:73
~lken 14:102 30:33
~lkin 14:37
~lkon 0:104
~llai 4:102 20:33
~llan 11:37
~llap 7:71 11:71
~llat 8:37
~llba 17:37
~llco 24:37
~lleg 2:37
~ller 9:24 13:24 16:132 17:60 20:24
~lles 2:37
~llet 26:75
~lleu 9:37
~lley 14:33 28:102
~llie 11:36 22:36
~llig 13:37
~llin 4:36 29:36
~llit 8:75
~llow 0:30 3:30 10:30 18:30 19:30 31:30
~llsh 19:37
~llst 28:37
~llte 0:71 21:33 27:33
~llti 19:75
~llum 13:75
~llun 6:92 16:27 22:27 23:27 29:27
~llzi 4:37
~lmen 18:37
~lmet 9:36
~lmin 18:120 22:29
~lmma 23:37
~lmre 23:37
~lmse 6:37
~lmst 23:37
~lmve 23:104
~lmäß 29:37
~loat 21:37
~loca 18:168
~lock 7:34 15:34 19:34
~lodi 3:104
~lody 3:75
~loge 4:34
~logu 4:73
~lome 27:160
~long 10:32 15:69 19:32 27:32
~lood 10:37
~look 13:36 28:36
~loom 0:34 3:73
~loop 21:33 24:102
~loor 28:36 30:36
~loos 0:34 15:73
~lope 24:37
~lord 18:37
~lori 15:37
~lose 5:34 24:73
~losi 18:32 22:124
~loth 20:104
~loud 14:102 22:33
~lour 7:75
~lowe 0:32 3:32 18:32 27:32 31:32
~lowl 5:37
~lpen 28:75
~lpin 28:37
~lsch 3:34 5:34
~lshe 19:37
~lskö 8:75
~lspi 31:37
~lste 28:37
~ltal 8:75
~lter 20:32 22:32 23:32 27:32
~ltfl 25:75
~lthy 0:37
~ltim 19:75
~ltin 0:37
~ltun 9:34 16:73
~ltwe 23:37
~lude 17:36 20:36
~luff 7:37
~luft 9:33 11:33 14:33
~lume 0:102 12:33
~lumi 13:104
~lunc 14:34 26:73
~lura 29:104
~lurr 5:126
~luss 1:105 4:20 5:54 15:82 19:20
~lutt 25:37
~lver 7:37
~lvol 20:37
~lway 1:37
~lwei 16:37
~lyin 30:37
~lyri 3:75
~lzbr 30:75
~lzei 26:75
~lzen 26:75
~lzge 10:37
~lzie 4:37
~lzig 26:37
~lzob 30:37
~lzug 1:37
~lzwa 10:37
~läch 25:100 30:69
~länd 18:102 23:33
~läng 27:37
~läru 4:37
~läse 13:37
~läss 20:36
~lätt 0:144
~lätz 18:37
~läuc 9:37
~läuf 21:33 27:71 31:33
~lück 6:75
~lüge 31:37
~lüss 21:144
~lüte 0:75
~mach 3:66 7:29 11:29 13:66 25:29
~made 11:75
~mage 10:37
~mahl 26:75
~main 27:75
~make 3:36 8:36
~mall 0:32 9:32 25:32
~manc 8:69 16:100
~mant 20:75
~mara 27:157
~mari 10:37
~mark 20:36 23:36
~mary 17:36 25:36
~masc 15:37
~mask 22:104
~matc 20:36 22:36
~mate 0:60 21:112 22:24 24:24 31:89
~mati 2:17 4:50 21:137 29:78 32:21
~mato 0:102 21:33
~matt 31:37
~matu 4:37
~mbau 19:37
~mber 2:34 29:34
~mbie 12:36 13:36
~mbil 20:37
~mbin 22:64 32:40
~mbit 31:37
~mble 16:104
~mbol 25:75
~mbre 14:75
~mean 29:37
~meck 26:37
~medi 24:37
~meer 10:104
~meet 16:37
~mehr 20:29 27:29 28:66 29:96
~meid 2:34 12:34 13:34
~meil 19:37
~meld 24:37
~meli 6:157
~melo 3:144
~mels 8:75
~memb 2:34 29:34
~memo 2:104
~menf 6:36 7:36
~ment 0:64 3:28 16:64 20:64 25:28
~meon 17:37
~mepa 25:104
~mera 5:125 16:54 22:20 32:39
~merk 2:34 27:34 29:34
~merp 0:104
~mers 17:36 18:36
~mert 23:37
~mesl 19:37
~mess 24:37
~meta 1:36
~mete 8:23 24:58 27:175 28:23
~meth 24:75
~metr 22:75
~mewh 28:37
~mewo 2:75
~mfeh 24:37
~micr 12:100
~mics 11:37
~midd 7:73 31:34
~midi 14:37
~mier 21:109 23:128 24:85
~miet 18:34
~migu 18:172
~mikr 12:140
~mila 29:37
~milc 8:37
~mild 26:37
~mile 19:34 27:73
~mimi 16:75
~mina 13:100 27:69
~mine 19:75
~minu 1:73 21:34
~misc 12:75
~mise 18:75
~miss 1:64 2:28 18:94 23:64
~mitn 14:75
~mits 3:104
~mitt 7:69 16:69 31:32
~mixe 12:37
~mkle 20:37
~mlau 8:37
~mlos 27:37
~mmar 23:33 29:71
~mmat 29:102
~mmed 24:37
~mmel 8:181 22:27
~mmer 0:96 14:29 23:29 30:66
~mmfe 24:37
~mmie 24:104
~mmin 2:29 6:66 24:29
~mmit 28:104
~mmut 1:75
~moba 17:75
~mobi 25:144
~mock 25:37
~mode 11:34 22:73
~moke 22:75
~moni 3:75
~mono 4:75
~mons 16:37
~mont 6:34 19:34 22:34
~mony 3:37
~moon 8:37
~moot 6:33 21:71 30:33
~morg 7:32 14:69 19:69
~mori 2:104
~morn 10:36 14:36
~morr 14:71
~mory 2:37
~mote 31:37
~moti 3:20 4:82 5:54 16:105 18:54 21:82
~moun 9:33 28:102
~mova 22:37
~move 6:63 12:27 16:27 22:63 31:27
~movi 0:32 23:124
~mpar 17:36
~mpas 28:75
~mpcu 6:37
~mpen 13:37
""",
"""
~mper 13:69 14:100
~mpet 27:37
~mpfa 20:37
~mpfe 11:33 12:102
~mpil 24:144
~mpon 3:75
~mpos 0:63 3:27 22:153
~mpre 12:37
~mpro 4:28 16:94 20:28 25:64 27:28
~mpty 18:75
~mrec 23:37
~msen 9:75
~mseq 6:37
~msta 23:37
~mste 1:75
~msti 1:37
~mten 11:37
~mtop 0:75
~muck 20:37
~muff 7:71 12:71
~mula 22:104
~mung 10:75
~musc 10:37
~musi 3:92 32:38
~must 15:37
~mute 1:75
~mver 23:104
~mwol 15:37
~mzie 20:37
~mzug 15:36
~mäßi 3:32 13:100 29:32
~möbe 30:37
~möch 18:37
~mögl 28:37
~müse 0:36 26:36
~müss 19:36 20:36
~nack 9:73 12:34
~nade 15:126
~nage 0:37
~naha 5:75
~nahm 5:112 12:112 18:24 19:24
~naht 6:37
~nail 30:75
~nalb 1:37
~nale 4:36 23:36
~nals 2:104
~nalz 1:37
~nanc 13:37
~nand 6:34
~napp 15:37
~narb 16:36
~narr 4:75
~nart 3:75
~nate 13:32 27:32
~nati 13:33 23:33 29:33
~natu 16:104
~natü 21:104
~nauf 12:33 19:33 25:33
~navi 25:144
~nbar 15:37
~nbau 27:37
~nbil 8:73 21:34
~nbla 3:37
~nbra 11:37
~ncel 1:37
~nces 27:37
~nche 8:75
~ncht 14:37
~ncia 29:37
~ncin 4:27 16:27 17:116 21:92
~ncip 19:75
~nclu 17:36 20:36
~ncoa 14:37
~ncou 16:37
~ncti 24:37
~nctu 9:75
~ndar 19:104
~ndau 22:37
~ndba 10:75
~ndch 15:37
~ndef 6:36
~ndep 4:36 23:36
~ndes 12:34 26:34
~ndet 10:37
~ndga 31:37
~ndge 11:36 12:36
~ndid 17:75
~ndie 23:37
~ndig 2:68 9:30 14:30 21:30 23:30
~ndin 3:28 4:94 24:28 29:64 30:28
~ndit 27:104
~ndle 9:71 11:71
~ndli 12:34 25:34 27:34
~ndlo 18:37
~ndlu 4:37
~ndma 11:75
~ndno 12:37
~ndon 15:34 18:73
~ndow 1:34 24:73
~ndpa 30:37
~ndre 18:75
~ndsp 31:37
~ndun 1:20 4:105 6:20 10:54 13:20 24:105 29:54
~ndur 27:104
~ndyv 17:75
~nead 7:75
~neak 27:37
~nebe 8:33 14:33 17:71
~nebu 8:37
~nect 1:126
~need 7:30 15:122 19:30
~nehm 1:22 12:57 14:57 17:22 18:160
~neid 6:71 15:33 30:33
~nein 6:37
~nell 28:37
~nema 23:104
~nend 14:75
~nenl 8:37
~nenp 16:37
~nenr 18:37
~nens 14:37
~nent 31:104
~nenw 6:37
~nerd 11:37
~nere 24:37
~neri 31:37
~ners 27:37
~nerw 22:37
~ness 5:34 13:73
~nest 24:75
~nete 7:58 8:130 18:23 21:111
~nets 8:104
~neue 0:36
~newa 11:36
~nexp 24:37
~nfac 7:33 18:33 25:33
~nfah 1:37
~nfal 7:37
~nfan 6:75
~nfli 4:126
~nflu 32:19
~nfol 3:37
~nfor 2:37
~nfrü 19:37
~nfän 27:37
~nfüg 6:37
~ngab 17:37
~ngar 21:37
~ngef 7:37
~ngfo 3:37
~ngig 3:104
~ngin 3:33 5:71 9:33
~ngle 5:37
~ngli 29:142
~nglä 13:37
~ngpf 0:37
~ngpu 22:37
~ngre 26:37
~ngsa 21:102
~ngsb 4:37
~ngsl 17:37
~ngsp 21:75
~ngss 2:73 6:34
~ngst 13:37
~ngsv 2:37
~ngth 5:37
~ngto 1:37
~ngua 29:36
~ngul 29:37
~ngut 11:37
~ngwr 3:37
~ngän 3:104
~nhar 7:37
~nhau 12:37
~nhei 4:36 29:36
~nhil 9:75
~nhof 1:68 18:30
~nhol 18:37
~nich 3:30 7:30 8:30 24:68 25:30
~nied 14:37
~nien 3:37
~nier 3:28 16:94 22:64 23:28
~nige 0:33 12:33 27:33
~nigs 31:37
~nigu 21:37
~nima 21:199 32:11
~nimi 21:126
~nion 26:75
~nish 19:33 23:33 27:33 30:33
~nisi 17:36
~nist 3:29 4:140 12:29
~nitt 5:23 6:162 15:23
~nitu 30:75
~nive 2:34 8:73
~nize 3:37
~njug 29:126
~nkag 11:37
~nkar 2:73 22:34
~nkel 5:30 8:68 11:68 13:30
~nken 21:36 22:36
~nker 9:75
~nkle 13:37
~nkli 8:37
~nkop 3:37
~nkte 8:73 22:34
~nkti 4:32 24:124
~nkun 1:75
~nkün 23:37
~nlad 17:75
~nlei 3:36 16:36
~nlic 8:34 13:73
~nlig 0:34 8:73
~nlin 10:36
~nmen 25:37
~nmet 28:37
~nnat 16:36 21:36
~nnec 1:126
~nnen 4:26 7:26 11:61 14:26 17:26 18:26 26:26 27:61
~nner 14:26 24:26 26:134 27:90
~nnig 14:37
~nnin 11:29 19:29 27:140
~nnof 11:104
~nnte 11:36
~nnun 4:104
~nnvo 27:37
~nnwe 5:75
~nnäh 15:75
~nobl 26:75
~nocu 8:37
~nofe 11:104
~nois 12:124
~nolo 4:75
~nomi 8:37
~nomy 8:37
~noon 10:36 19:36
~nopf 15:75
~nord 0:37
~nosa 23:37
~nosp 0:37
~nost 23:104
~nota 3:37
~note 2:71 3:71
~noth 2:33 8:33 31:33
~noti 2:75
~noun 29:37
~npac 14:37
~npla 2:69 4:69 19:32
~npro 7:30 16:30 20:98
~nprä 2:75
~nprü 2:75
~nrau 18:37
~nrav 15:75
~nreg 29:37
~nrei 23:36
~nrin 8:37
~nrol 17:75
~nsam 32:3
~nsch 1:107 5:55 6:21 8:21 14:107 16:21 22:21
~nscr 22:144
~nsec 6:37
~nsei 13:37
~nsem 16:104
~nsen 15:37
~nser 0:33 23:71
~nses 29:37
~nset 8:33 22:33 28:71
~nsfe 1:37
~nshi 5:34 14:73
~nsib 27:37
~nsic 25:37
~nsid 18:75
~nsin 3:36 23:36
~nsit 6:144
~nsiv 25:37
~nsla 29:75
~nsor 5:75
~nspe 18:37
~nspu 12:37
~nsta 19:37
~nsti 28:75
~nstl 13:37
~nsto 2:37
~nstr 3:33 16:33 24:33 28:33
~nsze 16:104
~ntag 4:33 6:33 19:33 22:33
~ntai 0:29 9:29 27:66 28:96
~ntax 24:126
~nted 18:36 22:36
~ntel 20:75
~nten 0:29 9:29 11:29 15:66 29:66
~ntfe 6:66 8:29 22:96 30:29
~ntie 5:104
~ntim 24:37
~ntin 20:36 21:36
~ntiv 29:37
~ntli 23:104
~ntma 22:37
~ntop 0:73 26:34
~ntra 2:66 13:66 16:29 18:29 25:29
~ntri 21:75
~ntro 4:34 6:34 21:34
~ntry 30:37
~ntse 22:37
~ntsu 17:37
~ntur 17:75
~ntwi 4:34 24:73
~ntüm 18:37
~nude 26:37
~nues 23:37
~nuit 20:37
~nunc 29:37
~nung 4:85 8:22 19:22 21:22 22:22 25:57 31:57
~nuou 21:37
~nupp 8:37
~nute 1:73 21:34
~nutz 2:32 5:32 25:100
~nvin 4:30 16:30 17:122
~nvol 27:37
~nwan 22:33 23:102
~nwar 8:36 11:36
~nwec 6:37
~nwei 5:68 16:122
~nwen 24:126
~nwer 13:37
~nwur 13:37
~nyon 0:37
~nzah 29:37
~nzel 21:104
~nzen 0:98 2:98
~nzie 20:75
~nzst 13:37
~nzug 20:104
~nzös 29:75
~näch 2:68 7:68 28:30
~näge 30:37
~nähe 15:124
~nähm 15:37
~nähr 0:37
~näht 15:75
~nübe 25:37
~oach 1:36 23:36
~oake 14:37
~oard 1:28 30:94 31:64
~oast 10:124
~obac 8:73
~obal 24:37
~oban 17:75
~obbl 9:98 30:98
~obel 30:37
~oben 16:75
~ober 25:69 28:32 30:69
~obil 25:144
~obje 5:69 22:100
~obla 26:75
~obse 8:37
~ocab 2:36
~ocal 5:34 12:73
~ocat 18:168
~ocea 10:37
~ocha 31:75
~oche 14:66 19:29 26:66 27:29
~ochw 10:37
~ochz 20:73 26:34
~ocke 7:30 8:30 10:30 11:30 14:30 15:30
~ocki 19:34 30:73
~ockn 0:32 11:124
~ocku 25:37
~ocky 8:36 28:36
~ocul 8:37
~ocus 5:104
~odel 11:34 22:73
~oden 24:32 30:124
~odie 3:102 8:33
~odin 24:34
~oduc 4:33 6:33 19:71
~oduk 19:37
~odwo 30:73
~ofen 7:32 11:124
~offe 0:34
~offi 23:37
~offk 15:75
~offs 10:37
~ofin 7:37
~ofoc 5:37
~ofon 12:122
~ofor 25:37
~oftb 13:37
~ofte 9:32 13:124
~oftw 6:33 24:102
~ogen 4:37
~oget 32:3
~ogge 27:126
~oggi 27:124
~ogra 5:70 6:12 19:12 24:177 25:70
~ogue 4:73
~ohfa 6:37
~ohre 30:37
~ohrw 3:75
~ohte 31:37
~ohto 11:37
~oice 12:100
~oide 8:37
~oint 21:73 28:34
~oire 20:37
~oise 12:124
~okab 2:37
~oked 1:75
~oken 12:75
~okes 9:75
~okie 7:37
~okin 13:32 19:32 26:32
~okou 28:37
~okto 28:37
~okus 5:37
~olat 21:75
~olde 20:104
~olen 2:69 18:32
~olge 3:71 6:33 21:33
~olia 0:37
~olis 30:37
~olke 14:104
~olla 7:71 11:71
~olle 2:24 15:24 16:24 17:149 25:24
~ollo 3:37
~olls 7:75
~ollt 0:100 21:32 27:32
~ollz 4:37
~olog 4:75
~olum 12:37
~olun 21:37
~olve 6:37
~olzb 30:75
~olzo 30:37
~omar 17:37
~omat 0:142 24:30
~ombi 22:64 32:40
~omeo 17:37
~omep 25:104
~omes 15:37
~omet 8:61 22:61 27:151
~omew 2:73 28:34
~omie 8:37
~omin 2:34 5:34 15:34
~omit 26:37
~ommt 7:28 11:28 21:94 23:28
~ommu 1:75
~omor 14:71
~omot 31:37
~ompa 17:33 28:71
~ompe 27:37
~ompi 24:144
~ompo 0:60 3:89 22:149
~ompr 12:37
~onal 1:69 16:32 23:32
~onar 3:75
~onau 12:36
~ondi 24:33 27:102
~onds 6:37
~oned 18:75
~onen 16:32 31:100
~oner 11:37
~ones 12:142 19:30
~onew 11:37
~onfl 4:126
~onfo 3:37
~onge 10:34 19:34 27:34
~ongw 3:37
~onie 3:75
~onig 8:34 14:34 26:34
~onin 15:33 17:33 26:71
~onio 26:75
~onis 3:30 4:142
~oniz 3:37
~onju 29:126
~onle 3:37
~onne 1:120 8:29 14:66
~onni 14:37
~onol 4:75
~onom 8:75
~onou 29:37
~onse 6:37
~onsi 25:37
~onsp 12:37
~onst 8:34 16:34 19:34
~onta 0:33 6:33 19:33 22:33
~onti 20:36 21:36
~ontr 13:71 21:33 25:33
~onts 25:75
~onun 29:37
~onvi 4:30 16:30 17:122
~onze 2:75
~oode 30:104
~oods 10:37
~oodw 30:73
~oofi 7:37
~ooke 1:75
~ooki 7:30 13:30 19:30 26:30
~ooko 28:37
~ools 30:75
~oomi 5:37
~oomy 3:75
~oons 8:37
~oopi 0:36 21:36
~oops 24:104
~oord 23:34
~oors 0:37
~oose 0:30 15:68 17:30 20:30 27:30
~oota 6:71 22:33
~ooth 6:33 21:71 30:33
~ooti 8:32 19:124
~oots 0:116 18:27 28:116
~ootw 20:37
~open 4:69 6:32 31:69
~oper 18:73 24:34
~opfe 0:75
~opfh 12:37
~opfp 0:37
~ophe 3:104
~opho 12:100
~opie 22:37
~opin 0:34 21:34 22:34
~oppe 13:37
~oppo 31:104
~oral 10:104
~oran 7:36 24:36
~orau 14:37
~orbe 2:71 4:33 19:33
~orbi 8:126
~orce 11:33 16:33 31:71
~orch 0:37
~ordb 0:37
~orde 3:120 5:29 9:29 29:29
~ordi 12:138 23:28
~ordn 25:37
~ords 3:69 12:32 29:69
~orec 14:124
~orel 10:75
~ores 4:37
~orfü 23:75
~orga 17:36
~orge 2:64 4:28 7:28 14:64 19:64
~orhe 14:75
~orie 20:37
~orin 15:37
~oris 2:37
~orit 24:75
~oriz 2:75
~orkb 30:37
~orki 30:73
~orko 27:37
~orks 15:69
~orle 2:75
~orma 2:32 16:100 20:32
~orme 11:29 17:96 23:29 29:66
~orms 23:36 29:36
~ormt 11:37
~orni 10:36 14:36
~orre 29:37
~orro 14:71
~orsp 17:144
~orst 23:37
~orta 26:37
~orte 6:100 18:32 29:32
~ortf 29:37
~orti 12:33 17:71
~ortl 17:104
~ortr 5:102 17:33
~orts 27:36 29:36
~orus 3:126
~orve 23:37
~oryl 4:37
~oryt 4:37
~orze 11:37
~orzi 19:37
~osaa 23:37
~osco 22:37
~osed 5:36 11:36
~osen 0:73 21:34
~oses 0:34 21:73
~oseu 5:37
~osin 18:37
~osio 22:126
~osit 19:29 22:157
~osko 22:37
~osmo 8:37
~ospe 0:37
~ospu 6:37
~ossf 6:37
~osta 23:104
~oste 25:36
~ostp 0:36 6:36
~ostu 16:29 20:120
~ostü 20:164 32:5
~osur 5:75
~otag 4:118 6:64 22:28
~otat 3:37
~otel 32:3
~oten 3:75
~otes 2:75
~othe 8:29 17:29 20:66 31:29
""",
"""
~othi 2:34 20:73
~othl 6:37
~otin 8:32 19:124
~otio 16:120 21:96
~otiv 3:28 4:94 5:64 18:64
~otiz 2:75
~otli 13:104
~otog 5:98 19:30
~otos 5:100 22:69
~otot 25:75
~otte 11:151 32:7
~otti 0:75
~otto 15:37
~otwe 20:37
~otyp 25:75
~ouds 14:37
~oudy 14:73 22:34
~ough 6:22 7:145 8:22 15:22 16:57 30:22
~ounc 21:124 29:32
~oung 17:37
~ount 9:32 28:100
~oura 16:37
~ourc 24:37
~ourd 7:104
~ourn 1:36 4:36
~ours 2:73 19:34
~ourt 18:75
~ouse 0:32 18:69 20:32
~oust 12:37
~outd 0:36 18:36
~oute 28:126
~outf 20:160
~outg 0:37
~outi 18:73
~outs 0:37
~oval 22:37
~ovem 16:37
~oven 7:37
~oves 25:36 31:36
~ovie 23:126
~ovin 0:37
~ovis 16:104
~owca 23:37
~owed 18:36 31:36
~owel 30:75
~ower 0:32 3:32 14:69 27:32
~owli 5:37
~owls 11:37
~owne 18:37
~ownh 9:75
~owre 17:75
~oxof 23:37
~ozea 10:37
~pace 2:36 8:36
~paci 6:34 25:73
~pack 14:36 28:36
~padd 1:37
~page 25:126
~pair 30:37
~pale 25:75
~pann 4:104
~pape 30:37
~para 24:75
~pare 2:33 20:71
~pari 30:37
~park 18:71 22:33
~pars 17:37
~part 1:114 3:26 22:134
~pass 1:78 3:50 17:17 20:50 23:17 25:50 28:50 32:8
~past 7:36 26:36
~path 28:75
~patt 15:37
~patz 2:37
~pauk 2:37
~paus 6:92 12:27 19:92 27:63
~pawn 31:37
~pcom 2:37
~pcut 6:37
~peak 12:73 28:34
~pear 10:34 21:34 22:34
~peci 28:37
~pect 18:34 22:34 24:34
~peda 9:183
~peec 12:36 29:36
~peed 5:34 21:34 27:34
~pefa 25:37
~pege 12:75
~pegg 3:75
~peic 9:34 24:73
~pekt 22:37
~pell 29:36
~pelt 13:37
~pend 23:36
~penh 12:37
~peni 4:69 6:32 31:69
~pens 4:71 19:33
~pent 30:75
~pepp 26:37
~pera 13:69 14:100
~perc 3:37
~perf 16:98 17:98
~perh 16:37
~perm 18:170
~perr 30:37
~pers 5:30 13:30 20:30 22:68
~pert 5:98 9:30 18:68
~pery 15:37
~perü 20:37
~peti 2:34 3:34 27:34
~pezi 22:37
~pfad 21:36 28:36
~pfan 20:33 26:102
~pfef 26:37
~pfei 12:37
~pfel 28:102
~pfen 0:68 11:30 12:30 21:68
~pfer 11:160
~pfhö 12:37
~pfla 0:172
~pfpf 0:37
~phas 21:37
~phen 3:37
~phil 9:37
~phon 12:179
~phot 5:122 19:30
~phra 29:37
~pian 3:34
~pice 26:75
~pict 5:102 6:33
~piec 30:29 31:157
~pieg 10:34 13:73
~piel 16:145 17:85 20:22 31:85
~pile 24:144
~pine 28:37
~ping 0:30 11:30 12:30 15:30 21:30 22:30
~pinn 11:37
~pitc 23:37
~pite 7:34 8:73
~plac 9:32 13:32 22:100
~plan 0:57 1:3 2:32 8:140 19:161 30:57 32:10
~plat 1:125 9:20 15:20 18:54 23:54 30:82
~play 4:73 12:34
~plic 6:66 17:66 20:29 24:66
~plit 6:36
~plos 22:126
~plur 29:104
~plyi 30:37
~plät 18:37
~pogr 25:104
~poin 28:37
~poke 9:71 12:71
~pola 21:75
~poli 30:37
~pond 24:37
~pone 31:104
~poni 3:75
~pons 25:37
~porc 11:37
~port 5:87 9:23 17:58 29:23 32:18
~porz 11:37
~pose 3:30 5:30 11:30 21:98
~posi 19:29 22:157
~post 0:68 6:30 16:30 25:30
~posu 5:75
~potl 13:104
~pott 0:58 11:147 32:3
~ppea 10:34 21:34 22:34
~ppel 13:37
~ppen 12:34 19:34
~pper 9:30 15:122 26:30
~ppin 12:36 15:36
~ppli 17:71 24:71
~pply 30:37
~ppon 31:104
~ppor 17:37
~ppos 11:37
~ppro 18:36 23:36
~prac 2:23 3:58 29:147
~prec 12:66 17:120
~pred 14:37
~prem 18:66 23:140
~prep 2:37
~pres 1:92 9:27 12:27 16:92 29:27
~prim 25:37
~prin 9:84 19:55 27:107 31:127
~pris 4:37
~priv 18:75
~proa 23:37
~prob 16:175 20:111
~prod 6:33 19:102
~prog 6:21 24:193
~prom 31:37
~pron 29:75
~proo 0:33 7:33 14:71
~prop 18:75
~prot 4:122 25:68
~prou 0:37
~prov 4:28 16:94 18:28 25:64 27:28
~prun 6:75
~präg 2:75
~prüf 1:23 2:175 12:23
~prün 11:75
~pses 11:37
~psin 11:37
~ptba 1:37
~ptda 17:37
~ptfi 4:73 20:34
~pthm 22:37
~ptio 24:37
~ptro 17:102
~ptur 31:126
~publ 18:33 23:102
~pult 12:37
~pulv 7:37
~pump 9:37
~punc 9:75
~punk 4:30 6:30 8:68 22:30 28:30
~pure 6:37
~pust 27:37
~päck 28:37
~päte 1:75
~pätu 1:104
~pült 10:37
~qual 12:73 17:34
~quar 31:37
~quee 31:37
~quel 13:73 24:34
~quen 6:155 12:64
~ques 29:37
~quic 6:36 26:36
~quie 1:36 9:36
~quir 17:34 19:34 29:34
~rach 29:160
~rack 5:27 11:92 12:92 22:63
~ract 2:24 3:60 4:89 20:24 21:24
~radf 9:37
~radh 9:37
~radr 9:37
~rads 9:37
~radw 9:37
~rafa 5:37
~rafi 5:33 25:71
~raft 8:37
~rage 10:28 16:28 18:28 19:28 20:64
~rahl 8:37
~rail 1:63 9:27 28:153
~rain 0:4 1:80 3:114 5:58 14:33 16:33 27:98 32:40
~rait 5:75
~rake 8:34 9:73
~raki 9:37
~rall 10:37
~rama 4:104
~rame 21:155 24:64
~rami 5:27 11:168 21:27
~ramm 2:18 6:18 24:138 29:122
~ranc 16:33 27:102
~rand 10:136 11:63
~rang 3:34 6:34 23:34
~rann 11:37
~rans 1:24 6:132 15:60 29:60
~rant 18:37
~ranz 29:75
~raph 5:69 19:32 25:32
~rasc 4:75
~rase 22:36 29:36
~rash 24:126
~rast 13:71 25:71
~ratc 30:37
~rate 16:33 26:71 31:33
~rath 18:28 27:155
~rati 2:71 4:33 19:33
~rato 4:37
~ratr 22:37
~ratt 9:37
~ratu 13:69 14:100
~ratz 30:75
~raub 30:126
~raum 18:37
~raun 0:37
~raus 5:63 12:92 14:27 16:27 23:27 30:27
~rave 8:71 15:71
~rawi 2:37
~rayi 15:75
~rays 24:37
~raße 8:36
~rbei 6:32 12:32 16:32 19:32
~rben 0:30 11:30 17:30 29:98
~rber 2:68 4:30 14:30 17:30 19:30
~rbes 2:34 16:34 27:34
~rbin 1:28 6:28 30:28 32:26
~rbit 8:126
~rble 6:37
~rbpa 25:37
~rbte 13:75
~rbun 17:144
~rcas 14:37
~rced 16:37
~rcel 11:36
~rchh 27:75
~rchi 0:37
~rcit 1:37
~rcus 3:37
~rday 26:37
~rdba 0:37
~rden 0:114 3:26 5:26 32:7
~rder 5:28 9:28 20:94 29:28
~rdga 31:37
~rdig 4:32 16:69 21:32 22:32
~rdin 0:26 1:26 12:134 23:26
~rdne 25:37
~rdou 7:104
~rdro 20:155
~rdün 26:37
~reac 8:34 23:34 28:34
~read 2:23 7:23 15:111 25:111
~reag 24:75
~reak 19:100 27:69
~real 22:75
~ream 23:144
~rear 6:37
~reas 9:75
~reat 10:68 27:98 31:30
~reca 2:30 14:122
~rece 10:73
~rech 12:60 17:112 23:60
~reci 26:37
~reck 27:75
~reco 12:142
~rect 0:24 16:149 29:24
~recu 6:37
~redi 14:36 26:36
~redu 12:71 13:33 26:33
~reel 17:75
~reen 4:52 22:155 23:104 24:19 25:52
~rees 5:37
~reez 5:33 24:102
~refl 13:201
~refr 3:157 25:29
~refu 7:37
~rege 14:185 29:22
~regi 1:61 16:151
~regn 14:37
~regu 29:104
~reha 19:37
~rehb 4:132 19:60 32:5
~rehe 16:177 18:102
~rehg 18:144
~rehk 18:37
~reho 18:179
~rehp 18:61 19:114 32:7
~rehs 11:36 19:36
~reht 19:157
~rehv 19:37
~rehw 19:37
~rehz 19:37
~reib 4:75
~reic 1:68 17:30 23:98
~reif 8:33 9:71 23:33
~reih 25:37
~reis 8:33 22:71
~reit 2:89 4:24 14:24 16:60 19:60 26:60
~reiß 11:30 15:142
~rekk 28:75
~rekt 24:37
~rele 23:160
~reli 10:75
~rell 14:75
~reme 1:34 2:34 29:34
~remi 18:66 23:140
~remo 6:66 12:29 22:66
~rems 9:126
~renc 29:102
~rend 12:28 13:28 16:64 22:118
~rene 32:19
~reng 28:37
~renn 5:64 11:138 27:28
~rent 1:26 3:26 10:90 12:26 18:26 25:26 29:61
~repa 2:34 30:73
~repe 2:36 3:36
~repl 9:33 22:102
~repo 0:102 29:33
~repp 12:37
~requ 12:69 17:32 19:32 29:32
~rere 20:34 27:34 29:34
~resc 19:73
~rese 1:170 29:28
~resh 4:37
~resp 24:36 25:36
~ress 1:79 9:18 10:18 12:18 16:79 17:18 20:51 32:10
~rest 16:69 26:69 27:32
~resu 17:36 27:36
~reta 2:37
~retc 15:75
~rete 9:37
~retr 10:75
~rett 26:61 30:151 31:61
~retu 1:32 22:69
~reun 25:37
~reus 26:37
~reve 4:69 12:69
~revi 2:142
~rews 30:75
~rexp 5:37
~reze 26:37
~rfac 11:30 25:98 30:30
~rfah 1:37
~rfen 0:30 5:98 18:68
~rfer 10:36 13:36
~rfig 31:37
~rflä 25:71 30:71
~rfor 16:98 17:98
~rfre 25:37
~rfst 5:37
~rfär 0:37
~rfüg 19:37
~rfüh 23:75
~rgan 4:32 6:32 17:32 29:32
~rgas 1:37
~rgaz 8:37
~rgen 7:29 14:66 19:66 28:66
~rger 12:36
~rges 2:73 4:34
~rget 2:75
~rgie 4:37
~rgru 5:98 12:68 22:30
~rgto 28:37
~rgum 16:37
~rgän 6:37
~rhal 16:37
~rhau 18:37
~rhei 22:75
~rher 14:75
~rhin 11:66 13:29 15:29 24:66 30:29
~rhol 2:34 21:34 30:34
~rhyt 3:142 16:30
~riab 24:75
~riag 1:37
~rial 22:37
~ribu 23:104
~rica 23:104
~rick 21:73 22:34
~rics 3:75
~ridi 9:37
~rieb 23:104
~ried 11:37
~rieg 2:34 13:34 30:34
~rier 5:34 25:34 30:34
~ries 20:37
~riff 3:37
~rift 6:30 25:142
~rige 16:37
~rigg 21:75
~righ 9:29 13:120 17:29 23:29
~rill 13:34 30:73
~rima 25:37
~rimm 6:126
~rinc 19:75
~rine 10:37
~rink 11:37
~rinn 17:37
~rint 27:126
~rior 18:104
~ripo 5:37
~ript 4:36
~risc 31:37
~rise 2:34 10:34 14:34
~risi 4:36 7:36
~riss 11:73 30:34
~rist 19:37
~rite 3:37
~rith 24:75
~riti 4:37
~ritt 9:33 16:33 21:33 27:33
~ritz 9:37
~riva 1:68 4:30 18:68 19:30
~rive 18:36 19:36
~riza 2:37
~rize 2:37
~rizz 14:37
~rkar 1:75
~rkau 23:104
~rkba 30:73
~rkbe 30:37
~rkei 19:36 25:36
~rken 2:26 7:26 8:90 16:26 20:26 24:26 29:61
~rker 8:37
~rkie 20:37
~rkin 18:32 30:69
~rkle 20:37
~rklä 4:36
~rkne 5:37
~rkou 27:37
~rkpl 18:37
~rkst 30:37
~rkze 30:37
~rlas 18:37
~rlau 18:37
~rlei 23:144
~rles 2:75
~rlic 21:100 26:69
~rlie 9:36 19:36
~rlän 23:37
~rmal 20:37
~rman 16:100 29:69
~rmat 2:37
~rmei 2:34 12:34 13:34
~rmen 11:28 20:64 23:28 25:28 27:28 29:64
~rmer 17:104
~rmie 18:37
~rmin 19:73
~rmis 18:104
~rmit 16:66 18:120
~rmon 3:104
~rmte 11:37
~rmup 27:37
~rnac 28:104
~rnat 23:34 27:34
~rnbi 8:75
~rnde 21:37
~rnen 2:94 6:64 8:28 22:28 30:28
~rney 1:36 4:36
~rnig 5:64 7:28 14:28 28:94
~rnin 10:36 14:36
~rnis 30:37
~rnit 30:75
~rnka 2:75
~rnoo 10:36 19:36
~rnpl 2:75
~rnsc 8:37
~rnst 2:37
~rnte 0:37
~rnun 8:36 22:36
~rnwa 8:37
~roac 23:37
~road 23:104
~robe 16:154 20:185 25:11
~roch 31:75
~rock 0:22 8:57 10:22 11:128 14:22 28:22 30:57
~rodu 4:32 6:32 19:100
~rofo 12:122
~rogr 6:21 24:193
~rohf 6:37
~roht 11:36 31:36
~roid 8:104
~roll 0:24 7:60 16:24 17:149
~romo 31:37
~rong 10:75
~roni 15:37
~rono 8:73 29:34
~ront 5:36 9:36
~ronu 29:37
~roof 0:33 7:33 14:71
~room 2:37
~roop 0:75
~root 0:126
~rope 18:75
~roph 3:94 12:94
~rops 22:37
~rors 24:37
~rose 0:75
~ross 6:36 8:36
~rost 0:34 14:73
~rota 4:126
~roth 17:37
~roto 22:71 25:71
~rotz 0:36
~roug 6:30 8:30 15:30 16:68 30:30
~roun 5:57 12:85 17:22 19:22 22:57 25:22 28:22
~rous 20:36
~rout 0:32 28:124
~rove 4:32 18:32 25:69 27:32
~rovi 16:104
~rown 7:37
~roße 23:37
~rpas 1:75
~rpat 2:37
~rpeg 3:75
~rpen 30:75
~rper 8:73 16:34
~rpfl 0:104
~rpla 1:75
~rpol 21:75
~rpri 4:37
~rpro 14:75
~rrad 9:195
~rran 3:34 6:34 23:34
~rras 4:75
~rrat 4:104
~rrau 5:37
~rray 24:37
~rrec 29:37
~rreg 29:104
~rrei 1:34 23:73
~rren 10:104
~rrho 30:37
~rria 1:37
~rric 2:36
~rrie 5:36 25:36
~rriv 1:71 19:71
~rror 24:75
""",
"""
~rrow 14:71
~rsag 14:75
~rsal 16:149 26:60
~rsea 23:37
~rsed 16:37
~rsen 17:37
~rset 22:33 29:71
~rsew 2:75
~rsic 25:104
~rsit 2:37
~rson 5:33 13:33 20:33
~rspe 22:75
~rspi 17:37
~rspr 17:126
~rspä 1:144
~rspü 10:37
~rsta 10:37
~rsti 28:37
~rsto 0:36 14:36
~rstä 12:37
~rstö 28:37
~rsum 8:37
~rtag 26:36 28:36
~rted 29:37
~rtei 2:33 7:33 19:33
~rten 0:55 1:21 2:84 6:84 24:21 26:21
~rter 1:36 29:36
~rtfo 29:37
~rthe 10:73 11:34
~rtic 22:102 29:33
~rtie 17:36
~rtig 23:104
~rtik 22:73 29:34
~rtil 0:37
~rtin 17:37
~rtio 12:37
~rtit 3:37
~rtli 17:104
~rtoo 21:75
~rtra 5:71
~rtri 23:104
~rtro 0:37
~rträ 5:36 17:36
~rtsc 27:37
~rtse 25:126
~rtst 29:37
~rtsz 1:37
~rtun 23:37
~rtup 24:75
~rtur 1:98 5:98
~rtya 18:75
~rtäg 28:37
~ruck 6:28 16:28 28:118
~ruhe 7:75
~rukt 24:37
~rule 29:37
~rumb 7:37
~rume 3:36 7:36
~rumm 12:126
~rump 11:37
~rums 3:75
~rund 4:27 5:92 12:63 17:27 22:27 27:27
~runn 27:172
~runt 0:36 24:36
~rupp 25:37
~rust 7:144
~ruth 4:37
~rval 27:75
~rvat 1:37
~rved 1:37
~rven 21:37
~rver 23:37
~rves 0:36 21:36
~rvic 1:102 23:33
~rvie 1:122 12:30
~rviv 0:37
~rwac 5:75
~rwar 11:37
~rwas 10:75
~rwat 0:36 10:36
~rweg 28:144
~rwer 26:37
~rwis 5:37
~rwur 3:75
~rwün 22:37
~ryin 11:75
~ryli 4:37
~ryon 17:36 19:36
~ryte 4:37
~ryth 2:36 24:36
~rywh 11:37
~rzah 29:75
~rzat 27:37
~rzel 0:73 11:34
~rzen 6:100 24:32 26:32
~rzes 17:37
~rzie 11:36 19:36
~rzäh 4:126
~räge 2:75
~rägl 22:75
~rägt 20:37
~ränd 5:33 10:102
~räte 25:37
~räum 18:37
~räus 12:104
~räut 0:73
~röff 23:71 31:71
~römu 10:75
~rötc 7:75
~röße 25:34
~rück 4:90 10:114 20:26 25:26
~rüfe 1:36 12:36
~rüfu 2:179
~rühb 11:37
~rühr 7:37
~ründ 4:37
~rüng 11:75
~rüst 28:37
~saal 23:37
~saat 0:37
~sabi 25:37
~sabl 21:104
~sack 28:124
~sadd 9:37
~safe 28:36
~sage 14:102 24:33
~sals 16:37
~salt 26:75
~salz 10:71 26:71
~samm 6:29 7:96 30:29
~sand 10:69 30:69
~sanf 6:37
~sang 3:37
~sapp 10:36 22:36
~sate 8:75
~sati 16:104
~satt 9:75
~satu 8:37
~satz 29:104
~sauc 26:160
~saue 7:37
~sauf 2:37
~saum 15:37
~sawd 30:37
~sbar 25:104
~sboa 31:37
~sbog 4:37
~sbri 23:37
~scal 3:37
~scap 8:37
~scen 4:66 20:66 28:66
~schm 20:36 26:36
~schn 5:15 6:172 8:15 14:47 15:47 28:15 30:15
~scho 4:34 7:34 27:34
~schp 12:33 30:102
~schr 4:54 11:54 21:20 25:125 27:20 30:105
~scht 5:71 16:33 22:33
~schu 2:30 4:30 20:68 27:30
~schw 5:90 10:26 16:26 21:61 22:61 28:26
~schä 5:140 26:66
~schü 11:36 31:36
~scop 8:32 22:32
~scor 3:37
~scou 18:73
~scov 4:37
~scra 30:37
~scre 4:54 22:125 23:105 25:54 30:54
~scri 4:36
~scul 11:37
~sdau 27:75
~sdru 16:36
~seam 15:37
~seas 10:33 23:33 26:71
~seaw 10:104
~seco 4:29 6:29 11:66 13:29 17:29 31:29
~secr 4:37
~secu 6:37
~seed 0:160
~seet 10:37
~sehe 25:37
~seid 15:37
~seil 22:104
~seit 13:63 25:168
~seku 6:37
~selb 21:122
~sele 17:37
~self 17:37
~selh 14:37
~seln 0:36 9:36
~selt 15:37
~semb 16:104
~send 23:37
~seng 1:37
~sens 5:73 27:34
~sent 29:104
~sepf 26:37
~sepl 0:37
~sequ 6:160
~sere 0:32 16:32 23:32 27:32
~seri 25:37
~sern 0:33 2:33 13:33 16:33
~sers 10:71 20:33
~serv 1:189 8:24 23:24
~sess 2:36
~sett 21:37
~setu 19:37
~setz 0:23 13:23 17:87 22:23 29:87 31:23
~seup 5:37
~seur 16:37
~seve 6:37
~sewi 4:32 15:100
~sewo 2:75
~sfad 6:37
~sfal 1:37
~sfer 1:37
~sflü 31:37
~sfra 15:37
~sgef 15:37
~sgel 13:75
~shad 4:23 13:162 22:111
~shak 9:37
~shal 0:34 10:34 29:34
~shap 11:37
~shar 5:104
~shba 4:104
~shca 2:126
~shed 23:37
~shee 3:36 19:36
~shel 10:75
~shif 9:73 14:34
~shin 5:30 8:30 10:30 14:68 30:30
~shio 20:37
~shir 20:34
~shoe 20:71 27:33
~shoo 8:21 18:127 19:158
~shop 31:100
~shor 6:87 10:130 17:87 23:23
~shot 5:29 6:66 17:120
~show 14:66 17:66 23:96
~shri 11:37
~shut 5:75
~sibi 25:37
~sibl 6:69 8:32 18:32 27:32
~sica 3:37
~sich 6:20 13:105 15:20 18:20 22:54 25:105 28:54
~side 0:33 11:33 18:71
~sieh 6:37
~sier 11:32 17:32 25:69
~sige 21:73
~sign 25:102
~sile 6:36 16:36
~sily 29:37
~simi 29:37
~simu 22:104
~sinn 27:37
~sion 2:117 3:15 12:15 16:75 18:75 22:97 23:47
~sisc 29:75
~site 18:33 22:71 25:33
~siti 6:134 19:26 22:114
~sito 25:75
~sity 2:37
~sitz 1:75
~sive 25:37
~skel 21:75
~skie 14:75
~skil 26:75
~skop 8:140 22:29
~skyl 22:37
~skör 8:75
~slan 23:126
~slat 29:75
~sleu 13:75
~slic 13:37
~slid 21:37
~slip 15:37
~slis 17:37
~slot 19:37
~slow 3:36 27:36
~slun 3:37
~smal 0:32 9:32 25:32
~smen 31:37
~smok 22:75
~smoo 6:33 21:71 30:33
~smos 8:37
~snap 15:37
~snea 27:37
~soak 14:37
~soba 24:37
~sofo 25:37
~soft 6:27 13:136 24:92
~soir 20:37
~soll 0:69 21:32 25:32 27:32
~solv 6:37
~some 17:36 28:36
~song 3:37
~soni 26:75
~sonn 8:34 14:73
~sons 2:37
~sori 20:37
~sort 17:37
~sory 20:37
~soun 3:98 29:30
~sour 7:102 24:33
~spac 2:33 8:33 25:71
~span 4:104
~spar 20:73 22:34
~spea 12:37
~spec 18:34 22:34 28:34
~spee 5:32 12:32 21:32 27:32 29:32
~spei 9:34 24:73
~spek 22:37
~spel 29:36
~spen 0:32 4:69
~sper 30:37
~spez 22:37
~spfa 21:37
~spha 21:37
~spic 26:75
~spie 10:17 13:50 16:137 17:78 20:17 31:120
~spin 11:37
~spit 7:37
~spla 19:37
~spli 6:102
~spok 9:71 12:71
~spon 24:36 25:36
~spor 9:33 32:1
~spos 19:37
~spot 13:104
~spra 29:160
~spre 12:66 17:120
~spri 9:87 27:111 31:130
~spro 0:37
~spru 6:75
~sprü 11:75
~spun 28:37
~spur 6:36 12:36
~spät 1:144
~spül 10:37
~squa 31:37
~sque 11:37
~sric 25:37
~sris 30:37
~sroo 2:37
~srüs 28:37
~ssaa 0:37
~ssag 24:37
~ssbo 31:37
~ssch 5:37
~ssed 1:73 2:34
~ssei 22:75
~ssel 11:32 21:124
~sseq 6:37
~sser 0:52 2:52 10:167 16:52 27:19 29:19
~sses 4:33 13:71 24:33
~sseu 16:37
~ssfa 6:37
~ssib 18:36 25:36
~ssic 28:75
~ssig 21:73
~ssin 20:37
~ssio 2:23 3:23 12:23 16:87 18:87 23:58
~ssme 31:37
~ssoi 20:37
~ssol 6:37
~sson 2:34
~ssor 20:75
~sspi 10:34 31:73
~sspr 29:126
~ssro 2:37
~sste 1:37
~ssto 2:75
~ssue 18:37
~ssun 6:37
~ssur 9:37
~ssze 5:71 20:71
~sszu 1:37
~stag 16:102 19:33
~stai 30:36
~stal 7:32 10:32 25:69 31:32
~stam 27:75
~stan 8:64 10:28 27:118 29:28
~stat 1:28 5:28 12:28 17:28 20:28
~stau 0:36 22:36
~stay 7:34 10:34 11:34
~stea 13:30 26:68 27:68 30:30
~stec 15:37
~sted 24:75
~stee 28:126
~steh 10:30 18:68 29:68 31:30
~stei 1:127 4:21 7:21 11:21 16:21 19:21 21:21 28:84
~stem 0:36
~stia 8:37
~stic 2:30 7:68 12:30 22:68
~stie 1:28 28:170
~stif 16:37
~stig 11:36 15:36
~stik 16:75
~stil 1:73 20:34
~stim 3:24 12:164 25:24
~stin 17:156 32:50
~stio 29:37
~stir 13:75
~stis 15:75
~stit 15:104
~stiv 23:126
~stli 10:33 13:33 20:33 31:33
~stoc 26:37
~stof 0:23 2:130 15:147
~stom 17:36 22:36
~ston 11:36 19:36
~stop 24:37
~stor 4:111 12:23 14:111 20:23
~stou 28:37
~stov 26:37
~stpr 0:36 6:36
~stra 8:58 10:87 16:87 31:23
~stre 8:20 15:54 16:54 23:142 27:54 28:20
~stri 23:104
~stro 3:96 8:66 10:66
~stru 3:36 24:36
~stry 7:37
~strä 10:37
~strö 10:75
~stuc 15:37
~stud 2:114 18:61 32:7
~stuh 30:73
~stum 20:122
~stun 9:32 19:32 22:69 28:32
~stur 14:64 16:118 24:64
~styl 20:37
~stän 9:33 12:33 25:71
~stär 8:36 12:36
~stöc 28:37
~stör 12:73 13:34
~stüc 27:36 30:36
~stüm 20:164 32:5
~stür 24:37
~sual 22:36 23:36
~subj 5:33 13:71 22:33
~subm 23:75
~subs 29:37
~such 17:71 18:33 25:33
~suel 22:37
~sues 18:37
~suff 29:37
~suga 7:37
~sume 17:34 27:34
~summ 3:33 28:102
~sung 2:66 6:29 16:120
~sunl 0:34 8:73
~sunn 14:37
~suns 5:29 8:29 14:66 22:29 28:66
~supp 11:29 17:29 26:120
~sure 2:33 5:71 9:33
~surf 10:34 11:34 30:34
~surp 4:37
~surv 0:37
~susp 4:75
~svor 2:37
~swah 17:104
~swen 2:75
~swer 23:37
~swäh 17:37
~symb 25:75
~synt 24:126
~szei 1:34 5:73
~szen 4:61 6:26 16:114 20:61
~szug 1:37
~säge 30:75
~sätz 12:36 19:36
~säum 15:37
~tabl 0:28 1:28 26:94 30:64
~tach 11:73 30:34
~tack 31:37
~tage 6:87 13:23 16:23 19:87 22:58 28:23
~tagi 16:75
~tago 4:144
~tail 15:75
~tain 0:26 2:26 9:26 27:61 28:90 30:26
~take 6:36
~tale 7:29 17:120 22:29 31:29
~tall 8:71 22:71
~talt 25:75
~tami 27:75
~tanc 27:126
~tand 8:36 10:36
~tang 10:37
~tant 8:36 29:36
~tape 17:37
~targ 8:37
~tark 29:36
~tarr 3:37
~tars 8:124
~tart 19:15 23:97 24:97 25:133 27:47 30:15
~tass 11:126
~tast 26:37
~tate 26:37
~tati 1:27 3:27 5:27 12:27 17:27 20:27
~taud 0:37
~tauf 5:37
~taus 9:34 22:34
~tawa 6:37
~taxf 24:37
~tays 7:34 10:34 11:34
~tbah 1:37
~tbar 6:37
~tbed 19:37
~tbla 11:37
~tboo 2:37
~tbox 13:37
~tche 7:71 15:33 30:33
~tchm 22:37
~tchy 3:37
~tdar 17:37
~tdoo 0:36 18:36
~tead 13:32 26:32 27:69 30:32
~team 26:37
~tech 22:37
~teck 15:37
~tect 17:73 20:34
~teep 28:126
~tegi 31:37
~tehe 18:75
~teht 10:33 29:71 31:33
~teif 16:36 21:36
~teig 1:138 4:28 7:64
~teik 2:37
~teil 1:27 2:27 19:27 28:92
~tein 7:34 11:34 19:34
~tele 8:151 32:7
~tels 31:37
~telt 16:36 24:36
~tely 24:37
~teml 27:37
~temp 3:30 13:68 14:98
~tems 0:37
~tena 25:36
~tenb 3:37
~tenc 29:75
~tend 8:71 17:33
~tene 15:36 31:36
~tenk 3:37
~tenl 10:37
~tenr 8:37
~tens 3:29 15:29 24:29 29:120
~tent 22:37
~tenw 13:37
~tenö 9:37
~teor 8:37
~terb 14:37
~terc 1:37
~terd 26:37
~tere 0:33 17:33 19:33 25:33
~terf 1:32 25:100
~terg 5:69 12:69 22:32
~teri 0:96 18:96 22:29
~term 19:73
~tern 8:125 10:20 12:20 15:20 19:20 23:20 27:82
~tero 8:104
~terp 1:32 14:69 21:69
~terr 2:32 9:100
~ters 1:30 4:30 23:30 24:30 29:30
~teru 22:37
~terv 12:33 27:71
~terw 28:75
~tery 11:116 26:27 32:9
~test 10:29 24:120
~tete 1:37
~text 2:33 3:33 22:71
~tfal 8:37
~tfen 19:37
~tfer 6:66 8:29 22:96 30:29
~tfeu 14:37
~tfig 4:73 20:34
~tfit 20:160
~tflä 25:75
~tfol 6:37
~tfor 1:66 23:66 29:96
~tgro 0:37
~tgrö 25:37
~than 17:37
~thau 18:37
~thea 23:144
~thei 16:75
~then 11:37
~ther 8:20 10:54 14:20 17:20 28:20 29:20 31:20 32:39
~thes 6:33 20:71 29:33
~thic 26:36 30:36
~thim 8:104
~thin 2:68 20:68 24:30 29:30
~thly 6:37
~thma 22:37
~thmu 3:34 16:34 24:34
~thod 24:75
~thon 27:157
~thou 0:27 2:27 3:27 5:27 6:63 13:27 27:27
~thre 2:30 15:122 31:30
~thro 8:33 15:33 16:71
~thun 14:37
~tial 8:37
""",
"""
~tica 29:37
~tice 2:34
~tick 1:118 2:28 7:64 23:28
~ticl 22:102 29:33
~tics 12:37
~tida 10:37
~tide 10:124
~tief 5:100 22:32 28:32
~tieg 1:29 28:157
~tier 17:33 32:1
~tiff 16:37
~tige 1:63 11:27 15:27 16:27 23:92
~tigk 0:36 14:36
~tigu 18:37
~tike 22:73 29:34
~tili 0:37
~till 1:75
~tilv 20:37
~time 1:21 6:144 14:21 19:107 24:21
~timi 19:36 21:36
~timm 3:24 12:164 25:24
~tinu 20:36 21:36
~tirn 13:75
~tisc 4:27 15:63 30:153
~tise 3:36
~tisi 3:37
~tist 17:36 20:36
~titc 15:104
~titi 2:34 3:34 27:34
~titu 3:37
~tiva 23:126
~tivs 18:37
~tize 2:75
~tjah 8:37
~tkam 27:37
~tlei 6:37
~tles 21:37
~tlic 13:28 20:28 23:94 25:94
~tlig 13:104
~tlin 9:34 10:34 31:34
~tlis 17:104
~tlos 6:37
~tman 22:37
~tmig 27:37
~tmus 15:37
~tneh 14:75
~tnes 13:75
~tnin 14:37
~tnis 2:75
~tobe 28:37
~tock 26:37
~toes 0:75
~toff 0:23 2:130 15:147
~tofo 5:37
~toge 32:3
~togr 5:98 19:30
~toma 0:140 17:29 24:29
~tomo 14:71
~tona 3:71 12:33
~tone 11:73 19:34
~tonf 3:37
~toni 8:34 14:34 26:34
~tonl 3:37
~tons 12:36 25:36
~tool 30:75
~toon 21:75
~topf 0:142 26:30
~tops 24:37
~tore 20:36
~torm 14:126
~tors 16:98 25:68
~tort 12:37
~tory 4:120 18:96
~tosc 22:37
~tosk 22:37
~toty 25:75
~tour 28:75
~tove 26:172
~tpla 19:75
~tpro 0:34 6:73
~tpum 9:37
~tpun 6:36 8:36
~tque 13:75
~trac 5:33 12:33 22:71
~trag 10:29 18:29 19:29 20:66
~trah 8:37
~trai 1:85 5:37 16:37 27:104 28:120 32:46
~tran 1:20 6:125 10:82 16:20 29:54
~tras 13:71 17:33 25:33
~trat 2:71 16:33 31:33
~trav 8:75
~traß 8:36
~trea 10:66 23:140
~trec 27:75
~tree 5:36
~trei 8:33 16:71 23:33
~trek 28:75
~tren 28:37
~trep 12:37
~tres 17:37
~tret 9:34 15:73
~trib 23:104
~tric 21:68 22:30 23:98
~trie 22:33 23:102
~trif 3:37
~trim 6:126
~trip 5:37
~trit 9:36 16:36
~troc 0:29 10:29 11:120 14:29
~trod 4:37
~trol 17:100 21:32
~tron 8:71 10:71
~trop 3:104
~trot 0:36
~trou 20:36
~truk 24:37
~trum 3:37
~trut 4:37
~träg 20:34 22:73
~trän 10:37
~trät 5:36 17:36
~tröm 10:75
~tsch 9:33 23:33 27:33 29:33
~tsei 22:32 25:124
~tset 13:37
~tsid 0:37
~tsin 3:75
~tsof 6:37
~tspi 31:37
~tspr 12:37
~tspu 28:37
~tsse 22:75
~tssz 20:75
~tste 29:37
~tstä 12:37
~tsuc 17:37
~tsum 3:37
~tsze 1:37
~ttac 11:71 30:33 31:33
~ttel 9:71 16:33 31:33
~tten 9:27 13:153 17:27 26:27
~ttfo 6:36 23:36
~ttin 0:58 2:58 14:23 20:111 21:23 27:23
~ttka 27:37
~ttle 16:37
~ttli 9:37
~ttmu 15:37
~tton 15:32 24:32 25:100
~ttpr 6:37
~ttpu 6:37
~ttso 6:37
~ttsp 31:37
~tuck 15:37
~tudi 2:34 18:73
~tudy 2:96 32:12
~tuel 1:36 19:36
~tuhl 30:73
~tume 20:122
~tund 19:37
~tunt 22:75
~tups 19:37
~tura 16:104
~turg 4:37
~turm 14:75
~turn 1:33 8:33
~turz 24:75
~tusc 22:75
~tuxe 20:37
~twar 6:33 24:102
~twas 24:37
~twea 20:37
~twee 6:107 12:55 17:21 21:107 25:21 29:21
~twei 23:37
~twic 4:32 12:32 24:69 31:32
~twin 5:36 8:36
~twis 4:104
~tyar 18:75
~tyle 20:37
~type 25:75
~typo 25:104
~tzba 29:37
~tzel 9:37
~tzen 2:26 12:26 17:61 22:26 29:90
~tzer 25:100 30:69
~tzli 0:36 19:36
~tzpl 1:75
~tzte 2:34 4:73
~tzun 13:33 17:71 29:33
~tägi 28:37
~tägl 10:37
~tänd 9:33 12:33 25:71
~tärk 8:36 12:36
~töck 28:37
~töpf 11:160
~töre 12:36 13:36
~törg 12:37
~tück 27:36 30:36
~tümb 20:37
~tüme 18:32 20:100
~tümp 20:37
~türl 21:104
~türz 24:37
~uage 29:36
~uali 12:75
~uall 17:36 23:36
~uare 31:37
~ubbl 11:75
~uben 30:104
~uber 26:37
~ubha 16:37
~ubje 5:33 13:71 22:33
~ubli 18:33 23:102
~ubmi 23:75
~ubni 18:37
~ubst 29:37
~ubwü 4:32 16:69 21:32 22:32
~uchs 4:37
~ucke 7:37
~uckl 6:37
~ucks 28:124
~ucti 6:34 19:73
~udel 26:37
~uden 0:37
~udie 4:33 23:102
~udio 6:63 12:92 18:63
~udit 17:193
~udiu 2:37
~udyi 2:37
~ueen 31:37
~uell 1:30 13:68 19:30 22:30 24:30
~uenc 6:102 12:33
~uenz 6:102 12:33
~uerd 0:37
~uern 31:75
~uert 7:36
~uess 4:37
~uest 29:37
~ufah 18:37
~ufba 8:36 25:36
~ufen 1:27 21:63 23:63 27:63
~ufer 27:73 31:34
~uffi 7:73 29:34
~uffl 12:75
~uffy 7:37
~ufga 2:75
~ufge 7:73 15:34
~ufhe 13:75
~ufhä 24:75
~ufkl 14:37
~ufna 5:112 12:112 18:24 19:24
~ufne 12:37
~ufsc 27:37
~ufst 28:126
~uftb 11:37
~uftf 14:37
~uftp 9:37
~uftr 16:34 27:73
~ufwä 27:37
~ufze 27:37
~ugab 15:37
~ugan 18:37
~ugar 7:37
~ugat 29:104
~ugau 1:37
~ugen 16:37
~ugfa 1:37
~ugge 24:37
~uggi 24:104
~ughc 6:37
~ugie 29:37
~ugus 8:37
~uhen 7:37
~uhlb 30:37
~uick 6:36 26:36
~uida 16:37
~uide 16:37
~uiet 1:36 9:36
~uild 4:33 18:71 27:33
~uire 17:34 19:34 29:34
~uita 3:75
~uity 20:37
~uken 2:37
~ukti 19:37
~uktu 24:37
~ular 2:29 8:29 29:120
~ulat 22:104
~ulen 0:37
~ules 19:36 29:36
~ulin 19:75
~ulis 18:75
~ulpt 11:37
~ulve 7:37
~umba 19:37
~umbr 14:75
~umen 0:98 3:30 15:30 16:30
~umes 20:37
~umid 14:37
~umin 13:104
~umkl 20:37
~umla 8:37
~umme 3:32 12:124
~ummi 28:104
~umpc 6:37
~umpe 9:37
~umpf 11:34 12:73
~umst 1:104
~umto 0:75
~umwo 15:37
~umzi 20:37
~umzu 15:36
~unce 21:73 29:34
~unch 14:32 23:32 24:32 26:69
~unci 21:102 29:33
~unct 9:73 24:34
~unda 22:37
~unde 6:24 10:24 13:24 14:24 17:24 19:24 27:60
~undg 12:37
~undi 3:37
~undl 25:37
~undn 12:37
~undo 15:37
~unds 3:37
~uner 22:37
~unes 10:37
~unex 24:37
~unft 1:75
~ungp 0:37
~ungs 2:89 4:24 13:24 17:24 21:112
~unig 21:37
~univ 2:34 8:73
~unke 8:71 13:33 22:33
~unkl 13:37
~unkt 4:60 6:24 8:60 22:24 24:112 28:24
~unli 0:34 8:73
~unna 16:36 21:36
~unne 27:75
~unni 27:144
~unny 14:37
~unra 15:75
~unre 29:37
~unsc 5:75
~unse 0:28 8:28 22:28 23:64 28:64
~unsh 5:34 14:73
~unst 13:37
~unta 9:33 28:102
~unte 0:60 2:24 9:24 15:24 28:60 29:24
~unti 24:37
~untm 22:37
~unts 22:37
~unwa 22:37
~unüb 25:37
~uous 21:37
~upco 2:37
~uphi 9:37
~upit 8:75
~upli 20:37
~uppe 8:29 25:29 26:120
~uppo 11:36 17:36
~uptb 1:37
~uptd 17:37
~uptf 4:73 20:34
~uptr 17:102
~urag 16:37
~ural 16:98 29:98
~uran 27:104
~urat 19:37
~urce 24:37
~urch 8:32 16:32 27:100
~urdo 7:104
~ured 9:37
~uren 2:27 4:63 6:27 22:27 31:116
~ures 1:29 2:29 5:96 16:29 22:29
~urfa 11:36 30:36
~urfe 10:37
~urgi 4:37
~urin 2:66 12:29 16:120
~urke 4:37
~urly 22:37
~urne 1:36 4:36
~urni 30:75
~urpr 4:37
~urre 10:104
~urri 5:37
~urry 5:102 26:33
~urse 2:75
~urty 18:75
~urve 21:75
~urvi 0:37
~urza 27:37
~urze 0:73 17:34
~urüc 10:124
~usab 25:37
~usam 6:29 7:96 30:29
~usau 2:37
~usbr 23:37
~usda 27:75
~usdr 16:36
~usen 6:33 19:102
~usep 0:37
~user 13:71 20:33
~uses 7:36 22:36
~usfa 1:37
~usfr 15:37
~usge 13:73 15:34
~usic 3:73
~usik 3:30 32:30
~usla 23:126
~usle 13:75
~usor 13:37
~uspe 4:75
~uspi 16:69 17:69 20:32
~usri 25:36 30:36
~usrü 28:37
~ussa 0:37
~ussc 5:37
~ussi 3:34 28:73
~ussp 29:126
~ussz 1:34 5:73
~usta 22:37
~uste 7:71 15:33 27:33
~usti 12:37
~usto 17:36 22:36
~usua 23:37
~usur 2:144
~uswa 17:104
~uswe 2:71 23:33
~uswä 17:37
~usät 19:37
~utat 26:37
~utaw 6:37
~utdo 0:36 18:36
~uten 1:75
~uter 0:71 1:33
~utfi 20:160
~utgr 0:37
~utin 18:73
~utio 23:37
~utiv 6:37
~utof 5:37
~utom 24:37
~utor 23:75
~utsc 29:37
~utsi 0:37
~utsp 12:37
~utst 12:37
~utte 5:69 7:69 25:32
~utto 24:33 25:102
~utun 29:36
~utze 2:32 5:32 25:100
~uxed 20:37
~uyer 23:37
~uzzi 12:75
~ußen 18:73 19:34
~ußer 27:37
~vabl 4:36 21:36
~vail 19:37
~vali 1:37
~vall 14:32 27:32 28:100
~vari 24:75
~varn 30:37
~vate 18:73 20:34
~vati 1:36 28:36
~veal 4:75
~vefo 12:37
~vege 0:33 26:102
~velo 24:37
~vels 12:104
~veme 16:37
~veni 2:36 14:36
~venl 13:75
~venp 7:37
~venu 18:36 23:36
~vera 6:37
~verc 14:37
~verd 26:37
~vere 5:36
~verf 0:36 19:36
~verg 2:71 4:33 29:33
~verh 11:66 13:29 15:29 24:66 30:29
~verk 23:102
~verl 9:26 18:26 23:134 26:26
~verm 2:30 12:30 13:30 16:68 18:30
~vern 7:30 14:30 28:98
~verp 1:73 2:34
~verr 4:36 5:36
~vert 0:28 2:28 19:28 23:94
~verw 0:32 5:100 26:32
~very 2:27 10:27 16:92 17:63 19:27 24:27
~verz 11:37
~verä 5:34 10:73
~verö 23:75
~vest 0:37
~vewa 18:37
~vice 1:102 23:33
~vide 6:71 17:71
~viel 3:30 8:30 17:68 21:30 27:30
~vier 1:111 3:87 21:58
~vies 23:37
~view 2:32 12:32 28:32
~viga 25:144
~vill 4:102 20:33
~vinc 4:30 16:30 17:122
~ving 0:33 7:33 13:33
~visa 16:104
~visi 2:116 6:63 8:27 25:63
~visu 22:75
~vive 0:37
~voca 2:33 12:71
~voic 12:102
~void 13:37
~voka 2:37
~voll 4:34 20:34 27:34
~volu 12:37
~vora 14:37
~vorb 2:71 4:33 19:33
~vord 5:36 9:36
~vorf 23:75
~vorg 4:37
~vorh 14:75
~vorl 2:75
~vors 17:142 23:30
~vort 26:37
~vorv 23:37
~vorz 19:37
~vsuc 18:37
~wack 5:71 30:71
~wage 1:75
~wahl 17:102
~walk 14:37
~wand 23:78 28:186 32:8
~want 22:37
~ward 20:155
~ware 6:28 11:64 18:64 24:94
~warm 27:37
~wart 8:37
~wasc 15:75
~wash 10:37
~wass 0:27 10:181
~wate 0:111 10:111 14:58 26:58
~wave 10:102 12:33
~wcas 23:37
~wdus 30:37
~wear 20:37
~weat 14:34
~webd 25:37
~webp 25:37
~webs 25:75
~wech 0:30 3:30 6:68 9:30 14:30
~weed 10:37
~week 14:36
~ween 6:107 12:55 17:21 21:107 25:21 29:21
~wege 28:37
~wegg 4:75
~wegs 6:34 28:73
~wegt 5:73 21:34
~wegu 21:172
~weic 10:33 13:102
~weig 21:37
~weim 10:104
~weis 16:142
~weit 1:24 5:89 10:24 17:60 19:24 20:60 23:24
~well 10:120 15:29
~welr 20:37
~wels 30:75
~welt 8:73 23:34
~wend 2:57 4:128 18:22 24:109
~weni 0:32 5:69 12:32 27:32
~wenk 5:37
~werb 17:160
~werd 0:36 5:36
~were 28:37
~werf 13:37
~werk 30:122
~wers 0:34 14:73
~wert 23:36 26:36
~wesh 0:36 29:36
~wett 14:68 27:30
~whee 9:138 11:94
~whet 29:37
~whil 5:29 7:29 11:29 24:29
~whis 7:37
~whol 2:37
~wice 12:36 31:36
~wich 4:34 21:34
~wick 4:34 24:73
~wide 5:100 23:69
~wieb 26:104
~wied 0:28 2:28 6:28 15:28 21:28 27:28 30:64
~wier 16:37
~wies 11:71 15:33 27:33
~wilt 0:37
~wind 1:28 10:28 14:28 21:28 22:64 24:64
~wing 2:32 15:100
~wink 5:36 8:36
~winn 31:75
~wire 22:75
~wirk 5:32 16:32 20:32 21:32 25:32
~wist 4:104
~with 0:27 2:27 3:27 5:27 6:63 13:27 27:27
~witt 14:37
""",
"""
~wlig 5:37
~wner 18:37
~wnhi 9:75
~wobb 9:98 30:98
~woch 14:69 19:32 27:32
~wolk 14:104
~woll 15:37
~womi 26:37
~womm 5:75
~wood 30:142
~wora 7:36 24:36
~word 12:34 29:73
~work 2:107 15:55 27:21 30:84
~wort 29:73
~woul 3:32 4:32 8:32 12:32 20:32
~wpoi 28:37
~wree 17:75
~writ 3:36 4:36
~wung 21:37
~wurf 13:36
~wurm 3:75
~wurz 0:75
~wähl 5:34 13:34 17:34
~währ 16:75
~wärm 27:37
~wäss 0:37
~wölk 14:37
~wört 29:37
~wüns 16:36 22:36
~würd 4:32 16:69 21:32 22:32
~würz 26:75
~xact 3:37
~xams 2:104
~xcep 24:37
~xedo 20:37
~xfeh 24:37
~xoff 23:37
~xpec 24:37
~xplo 22:126
~xpos 5:104
~xpre 1:98 16:98
~xtbo 2:37
~xter 18:104
~xtra 17:33 19:102
~xtur 22:75
~yard 18:75
~ybac 12:37
~ycle 9:94 21:64
~ycli 9:73
~year 20:37
~yeas 7:75
~yell 0:37
~yers 23:37
~yest 26:37
~yfra 21:172
~ying 2:29 11:66 15:66 22:29 30:29
~ylig 13:37
~ylin 4:36 22:36
~ymbo 25:75
~ynta 24:126
~yone 0:34 17:34 19:34
~youn 17:37
~yout 25:144
~ypef 25:37
~ypog 25:104
~yric 3:75
~ytel 4:37
~ythi 2:36 24:36
~ythm 3:142 16:30
~yvid 17:75
~ywhe 11:37
~zahl 29:75
~zati 2:37
~zatm 27:37
~zbau 29:37
~zbre 30:75
~zean 10:37
~zeic 21:172
~zeig 4:33 16:71 24:33
~zelb 21:37
~zell 11:37
~zeln 0:71 21:71
~zend 29:75
~zene 4:64 6:28 16:28 20:64 26:28
~zeni 16:104
~zent 2:71 29:71
~zept 26:37
~zerf 25:37
~zero 25:37
~zeug 3:36 30:36
~zgeh 10:37
~zial 22:37
~zieh 4:15 10:97 11:15 14:15 19:15 20:117 31:133
~ziel 25:37
~zimm 0:104
~zing 8:33 11:33 12:71
~zipp 15:104
~zlic 19:37
~zlin 0:37
~zobe 30:37
~zoom 5:37
~zpla 1:75
~zste 13:37
~zten 4:37
~zube 26:37
~zuck 7:37
~zufa 18:37
~zuga 1:34 15:34 18:34
~zugf 1:37
~zung 13:33 17:71 29:33
~zurü 10:124
~zusa 6:29 7:96 30:29
~zusc 15:33 23:71 30:33
~zusä 19:37
~zuta 26:37
~zwas 10:37
~zwei 10:98 17:30 20:68
~zwie 26:104
~zwis 2:57 3:22 6:85 8:22 12:22 21:57 29:22
~zzin 12:75
~zzle 14:37
~zähl 4:126
~zösi 29:75
~ßena 19:37
~ßend 18:75
~ßige 3:33 13:71 29:33
~ßver 15:104
~äche 25:100 30:69
~ächs 2:68 7:68 28:30
~ächt 2:75
~äden 15:37
~ägel 30:37
~ägen 2:71 30:71
~ägig 28:37
~ägli 10:34 22:73
~ähen 15:124
~ähle 4:120 5:29 13:29 17:29
~ählu 4:37
~ähma 15:37
~ähre 16:75
~ährs 0:37
~ährt 1:75
~ähte 15:75
~ällt 7:37
~älte 20:37
~ämpf 12:37
~ände 5:18 10:79 18:79 21:51 23:18 25:51 29:18
~ändi 9:37
~ändl 12:37
~änge 0:68 6:30 24:30 27:68
~ängi 3:104
~ängt 24:75
~ärbe 0:37
~ärfe 5:140 26:66
~ärke 8:36 12:36
~ärme 27:37
~ärun 4:37
~äser 13:37
~ässe 0:37
~ässt 20:37
~ätet 1:75
~ätte 0:144
~ätun 1:104
~ätze 12:36 18:36
~ätzl 19:37
~äuch 9:37
~äude 18:75
~äufe 21:33 27:71 31:33
~äume 15:36 18:36
~äusc 12:104
~äute 0:73
~äßig 3:32 13:100 29:32
~öbel 30:37
~öchs 10:37
~öcht 18:37
~öcke 28:37
~öffe 23:104
~öffn 24:96 31:66
~ögli 28:37
~öhen 28:37
~ölkt 14:37
~ömun 10:75
~önig 31:181
~öpfe 11:160
~ören 12:100 13:32 17:32
~örer 12:37
~örge 12:37
~örni 5:75
~örpe 8:73 16:34
~örte 29:37
~ösew 4:37
~ösis 29:75
~ötch 7:75
~übel 30:37
~über 4:51 6:79 10:18 18:18 25:79 28:79 29:51
~ückb 4:104
~ücke 6:71 20:33 25:33
~ückw 10:37
~üfun 2:179
~ügba 19:37
~ügel 15:36 31:36
~ügen 6:37
~ühbr 11:37
~ühle 11:37
~ühne 16:37
~ühre 7:36 23:36
~ührt 16:34 28:73
~ühru 23:37
~ümbi 20:37
~ümer 18:37
~ümme 23:37
~ümpr 20:37
~ündc 15:37
~ünde 4:37
~ündi 23:37
~ünen 10:37
~ünge 0:71 11:71
~ünne 26:75
~ünsc 16:36 22:36
~ünst 26:37
~üpfe 21:75
~ürdi 4:32 16:69 21:32 22:32
~ürfe 0:34 18:73
~ürli 21:104
~ürze 6:98 24:30 26:68
~üsep 26:37
~üsse 11:29 19:29 20:29 21:120
~üssi 21:75
~üste 10:144
~üstu 28:37
~üten 0:37
~ütte 28:104
~ütze 31:37
älter 20:37
ändere 21:73
ändern 32:3
ändert 29:37
öffentlich 23:37
öffnen 24:104
ölen 9:37
übe 29:104
üben 2:73 3:34
über 7:28 19:28 22:28 31:138
überblendung 6:37
übergang 6:37
übergänge 6:37
überhaupt 18:37
übernachten 28:104
überraschende 4:75
übersetzen 29:37
übersetzung 29:37
übersichtlich 25:37
übersichtlicher 25:37
überspült 10:37

"""]
        for chunk in chunks {
            for line in chunk.split(separator: "\n") {
                let fields = line.split(separator: " ")
                table[String(fields[0])] = fields.dropFirst().map {
                    let pair = $0.split(separator: ":")
                    return (Int(pair[0])!,Int(pair[1])!)
                }
            }
        }
        return table
    }()
    static func learnedScores(_ text: String) -> [Int] {
        var scores = Array(repeating: 0, count: 33)
        guard text.utf8.count <= 384, !text.utf8.contains(0) else { return scores }
        let line = text.lowercased().precomposedStringWithCanonicalMapping
        let words = Set(line.components(separatedBy: CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzäöüß").inverted))
        for word in words where word.count >= 3 {
            for (i,w) in learned[word] ?? [] { scores[i] += 2*w }
            if word.count <= 4 { continue }
            let letters = Array(word)
            let keys = Set((0...(letters.count-4)).map { "~" + String(letters[$0..<($0+4)]) })
            var parts = Array(repeating: 0, count: 33)
            for key in keys {
                for (i,w) in learned[key] ?? [] { parts[i] += w }
            }
            for i in parts.indices { scores[i] += min(170,parts[i]/2) }
        }
        return scores
    }

    static func learnedClass(_ text: String) -> Int? {
        let scores = learnedScores(text)
        let i = scores.indices.max { scores[$0] < scores[$1] }!
        let second = scores.indices.filter { $0 != i }.map { scores[$0] }.max()!
        guard i < 32, scores[i] >= 370, second < 370, scores[i]-second >= 290 else { return nil }
        return i
    }

    public static func encode(_ text: String) -> [Double]? { resolve(text).vector }

    /// Ordinal evidence for a topic decision. This is not a probability.
    public enum Confidence: String, Sendable {
        case unscored, weak, ambiguous, supported, strong
    }
    public static func confidence(_ text: String) -> Confidence { assessment(text).1 }
    private static func resolve(_ text: String) -> Evidence { assessment(text).0 }

    private static func assessment(_ text: String) -> (Evidence, Confidence) {
        let raw = candidate(text)
        if raw.conflict { return (raw, .ambiguous) }
        guard let vector = raw.vector, text.contains("?") else { return (raw, .unscored) }
        let matches = domains.map { similarity(vector, $0.vector) }
        guard let index = matches.indices.max(by: { matches[$0] < matches[$1] }),
              matches[index] >= 0.80,
              matches.indices.allSatisfy({ $0 == index || matches[index] - matches[$0] >= 0.10 })
        else { return (Evidence(conflict: true), .weak) }
        let domain = domains[index]
        let words = Set(text.lowercased().precomposedStringWithCanonicalMapping
            .components(separatedBy: CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzäöüß").inverted)
            .filter { !$0.isEmpty })
        let hits = words.intersection(domain.strong.union(domain.weak)).count
        let anchor = semantic(words) == index || covered(words) == index || hits >= 3 || !words.isDisjoint(with: domain.strong)
            || domain.pairs.contains { $0.isSubset(of: words) }
        let scores = learnedScores(text)
        let own = scores[index], reject = scores[32]
        let other = (0..<32).filter { $0 != index }.map { scores[$0] }.max()!
        if !words.isDisjoint(with: ["und","and","both","plus","sowie","versus"]),
           other >= 100, own - other < 50 || hits < 2 {
            return (Evidence(conflict: true), .ambiguous)
        }
        if reject >= max(100,own) || (!anchor && (own < 350 || own <= other + reject)) {
            return (Evidence(conflict: true), .weak)
        }
        return (raw, own >= 370 && own - max(other,reject) >= 290 ? .strong : .supported)
    }

    private struct Relation {
        let domain: Int
        let nouns, predicates: Set<String>
    }
    private static let forms: [String:Int] = [
            "abfahrt": 2,
            "akkorde": 8,
            "akkorden": 8,
            "akt": 1,
            "animation": 18,
            "anschluss": 1,
            "anschlusszug": 1,
            "antagonist": 1,
            "aperture": 16,
            "app": 2,
            "application": 16,
            "audition": 16,
            "auditions": 32,
            "aussprache": 2,
            "backpack": 16,
            "bewegung": 2,
            "bishop": 16,
            "blade": 16,
            "blende": 2,
            "blocking": 16,
            "blumenerde": 2,
            "blätter": 8,
            "blättern": 8,
            "boden": 1,
            "bowl": 16,
            "brake": 16,
            "brakes": 32,
            "bread": 16,
            "bremsbeläge": 8,
            "bremse": 2,
            "bremsen": 8,
            "brennweite": 2,
            "brot": 4,
            "broth": 16,
            "brühe": 2,
            "callback": 16,
            "callbacks": 32,
            "camera": 16,
            "cards": 32,
            "casting": 4,
            "chain": 16,
            "chords": 32,
            "chorus": 16,
            "clay": 16,
            "clip": 17,
            "clips": 40,
            "code": 16,
            "compositing": 20,
            "compost": 16,
            "connection": 16,
            "contract": 16,
            "coral": 16,
            "costume": 16,
            "costumes": 32,
            "crust": 16,
            "dame": 2,
            "departure": 16,
            "dialog": 1,
            "dialoge": 8,
            "dialogue": 16,
            "dough": 16,
            "drehbuch": 4,
            "drehgenehmigung": 2,
            "drehort": 1,
            "drehplan": 1,
            "drehtag": 1,
            "drehtage": 8,
            "drehtagen": 8,
            "ebbe": 2,
            "einzelbilder": 8,
            "ending": 16,
            "erde": 2,
            "erlaubnis": 2,
            "faden": 1,
            "farbpalette": 2,
            "figur": 2,
            "figuren": 8,
            "flashcards": 32,
            "flut": 2,
            "focus": 16,
            "fog": 16,
            "fokus": 1,
            "font": 16,
            "fonts": 32,
            "frames": 32,
            "function": 16,
            "functions": 32,
            "funktion": 2,
            "funktionen": 8,
            "gain": 16,
            "garderobe": 2,
            "garn": 4,
            "gefäß": 4,
            "genehmigung": 2,
            "gepäck": 4,
            "geschwindigkeit": 2,
            "gewitter": 4,
            "gezeiten": 8,
            "glasur": 2,
            "glasuren": 8,
            "glaze": 16,
            "glazes": 32,
            "grammar": 16,
            "grammatik": 2,
            "greenscreen": 16,
            "handlung": 2,
            "harmonies": 32,
            "hauptfigur": 2,
            "hefe": 2,
            "henkel": 9,
            "hike": 16,
            "hikes": 32,
            "hinterrad": 4,
            "inbetweens": 32,
            "inszenierung": 2,
            "intervalle": 8,
            "intervallen": 8,
            "intervals": 32,
            "kamera": 2,
            "karteikarten": 8,
            "keimling": 1,
            "keimlinge": 8,
            "keimlingen": 8,
            "kette": 2,
            "keyframe": 16,
            "keyframes": 40,
            "keying": 20,
            "king": 16,
            "kinostart": 1,
            "kleidung": 2,
            "klinge": 2,
            "knight": 16,
            "kompost": 1,
            "korallen": 8,
            "korallenriff": 4,
            "kostüm": 4,
            "kostüme": 8,
            "kostümen": 8,
            "kruste": 2,
            "könig": 1,
            "lamp": 16,
            "lampe": 2,
            "lampen": 8,
            "lamps": 32,
            "lauftempo": 4,
            "lauftraining": 4,
            "lautstärke": 2,
            "layout": 20,
            "leaves": 32,
            "lens": 16,
            "lenses": 32,
            "lernkarten": 8,
            "lernstoff": 1,
            "level": 16,
            "levels": 32,
            "licence": 16,
            "license": 16,
            "lights": 32,
            "linse": 2,
            "linsen": 8,
            "lizenz": 2,
            "lizenzvertrag": 1,
            "logo": 20,
            "loop": 16,
            "loops": 32,
            "luggage": 16,
            "läufer": 9,
            "markers": 32,
            "mask": 16,
            "maske": 2,
            "masken": 8,
            "masks": 32,
            "material": 16,
            "melodie": 2,
            "melody": 16,
            "mic": 16,
            "microphone": 16,
            "microphones": 32,
            "mikro": 4,
            "mikrofon": 4,
            "mikrofone": 8,
            "mikrofonen": 8,
            "mond": 1,
            "monde": 8,
            "monden": 8,
            "moon": 16,
            "moons": 32,
            "movement": 16,
            "nadel": 2,
            "nadeln": 8,
            "nebel": 1,
            "nebenfigur": 2,
            "needle": 16,
            "needles": 32,
            "noten": 8,
            "notes": 32,
            "notizen": 8,
            "nähte": 8,
            "nähten": 8,
            "objektiv": 4,
            "objektiven": 8,
            "orbit": 16,
            "outfit": 16,
            "outfits": 32,
            "pace": 16,
            "pack": 16,
            "pawn": 16,
            "pedal": 4,
            "pedale": 8,
            "pedals": 32,
            "pegel": 1,
            "permission": 16,
            "permit": 16,
            "permits": 32,
            "pflanze": 2,
            "pflanzen": 8,
            "piece": 16,
            "planet": 17,
            "planets": 32,
            "plant": 16,
            "plants": 32,
            "plot": 16,
            "pottery": 16,
            "premiere": 18,
            "probe": 2,
            "proben": 8,
            "program": 16,
            "programm": 4,
            "pronunciation": 16,
            "protagonist": 1,
            "queen": 16,
            "rain": 16,
            "rechte": 8,
            "rechten": 8,
            "reef": 16,
            "reefs": 32,
            "reflector": 16,
            "reflektor": 1,
            "refrain": 1,
            "regen": 1,
            "rehearsal": 16,
            "rehearsals": 32,
            "reifen": 9,
            "release": 16,
            "revision": 16,
            "riff": 4,
            "rights": 32,
            "rook": 16,
            "roots": 32,
            "route": 18,
            "rucksack": 1,
            "rucksäcken": 8,
            "rückruf": 1,
            "sauce": 16,
            "sauerteig": 1,
            "saw": 16,
            "scene": 16,
            "scenes": 32,
            "schale": 2,
            "schedule": 16,
            "schedules": 32,
            "scheinwerfer": 9,
            "scheinwerfern": 8,
            "schleife": 2,
            "schleifen": 8,
            "schlüsselbilder": 8,
            "schlüsselbildern": 8,
            "schnee": 1,
            "schnitt": 1,
            "schrift": 2,
            "schriftart": 2,
            "schriftarten": 8,
            "schärfe": 2,
            "screenplay": 16,
            "script": 16,
            "seams": 32,
            "seedling": 16,
            "seedlings": 32,
            "service": 16,
            "setzling": 1,
            "setzlinge": 8,
            "setzlingen": 8,
            "shoots": 32,
            "shutter": 16,
            "snow": 16,
            "softbox": 16,
            "soil": 16,
            "soup": 16,
            "soße": 2,
            "speed": 16,
            "spotlight": 16,
            "springer": 9,
            "sprouts": 32,
            "spur": 2,
            "spuren": 8,
            "stars": 32,
            "sterne": 8,
            "sternen": 8,
            "stitches": 32,
            "stock": 16,
            "stoff": 1,
            "storm": 16,
            "substrate": 16,
            "suppe": 2,
            "szene": 2,
            "szenen": 8,
            "säge": 2,
            "sägeblatt": 4,
            "tagesdisposition": 2,
            "teig": 1,
            "temperatur": 2,
            "temperature": 16,
            "temperaturen": 8,
            "temperatures": 32,
            "tempo": 4,
            "thread": 16,
            "tide": 16,
            "tides": 32,
            "timeline": 16,
            "timetable": 16,
            "tire": 16,
            "tires": 32,
            "ton": 1,
            "tonspur": 2,
            "track": 16,
            "tracking": 20,
            "tracks": 32,
            "trail": 16,
            "train": 16,
            "training": 4,
            "trains": 32,
            "transitions": 32,
            "triebe": 8,
            "trieben": 8,
            "tune": 16,
            "turm": 1,
            "typeface": 16,
            "typography": 16,
            "tyre": 16,
            "tyres": 32,
            "töne": 8,
            "tönen": 8,
            "umlaufbahn": 2,
            "value": 16,
            "values": 32,
            "variable": 18,
            "variablen": 8,
            "variables": 32,
            "verben": 8,
            "verbindung": 2,
            "verbs": 32,
            "videospur": 2,
            "videospuren": 8,
            "vocabulary": 16,
            "vokabelkarten": 8,
            "vokabeln": 8,
            "volume": 16,
            "vorderrad": 4,
            "vorsprechen": 4,
            "wanderung": 2,
            "wanderungen": 8,
            "wanderweg": 1,
            "wardrobe": 16,
            "waves": 32,
            "wellengang": 1,
            "wert": 1,
            "werte": 8,
            "wheel": 16,
            "wheels": 32,
            "wind": 17,
            "windböen": 8,
            "words": 32,
            "workout": 16,
            "wurzeln": 8,
            "wörter": 8,
            "yeast": 16,
            "zeitplan": 1,
            "zug": 1,
            "zwischenbilder": 8,
            "züge": 8,
            "zügen": 8,
            "übergang": 1,
            "übergänge": 8
    ]
    private static let deModal = Set("kann darf soll muss sollte dürfte könnte möchte würde".components(separatedBy: " "))
    private static let enModal = Set("can could should may would must".components(separatedBy: " "))
    private static let deSingular = Set("ist wird bleibt hat passt fehlt bricht reißt klemmt welkt fault wächst steigt fällt kippt dreht rotiert verschwindet flackert flimmert verschiebt trocknet austrocknet absagt ausfällt abläuft verfällt blockiert hängt ruckelt kocht rauscht verrutscht scheitert".components(separatedBy: " "))
    private static let dePlural = Set("sind werden bleiben haben passen fehlen brechen reißen klemmen welken faulen wachsen steigen fallen kippen drehen rotieren verschwinden flackern flimmern verschieben trocknen austrocknen absagen ausfallen ablaufen verfallen blockieren hängen ruckeln kochen rauschen verrutschen scheitern".components(separatedBy: " "))
    private static let enSingular = Set("is was has does gets starts keeps becomes breaks snaps jams wilts rots rises drops expires disappears vanishes fails flickers shifts moves drifts fits dries slips stops cracks boils squeaks".components(separatedBy: " "))
    private static let enPlural = Set("are were have do get start keep become break snap jam wilt rot rise drop expire disappear vanish fail flicker shift move drift fit dry slip stop crack boil squeak".components(separatedBy: " "))
    private static func tokens17(_ text: String) -> [String] {
        text.lowercased().precomposedStringWithCanonicalMapping.split { !$0.isLetter }.map(String.init)
    }
    private static func agreement(_ item: Request) -> Int {
        guard item.resolvedByContext, case .standard(let original) = item.work.turn.decision else { return 0 }
        let words = tokens17(original)
        let indices = words.indices.filter { forms[words[$0]] != nil }
        guard let last = indices.last, let head = forms[words[last]] else { return 0 }
        if indices.count == 1 { return head }
        // In a contiguous English noun phrase the final noun controls number.
        guard indices.count == 2, indices[0] + 1 == last,
              let modifier = forms[words[indices[0]]], (modifier & 48) == 16,
              (head & 48) != 0 else { return 0 }
        return head & 48
    }

    // Only veto a proposed reference in a recognised clause. Never create a link.
    private static func mismatch(_ text: String, _ mask: Int) -> Bool {
        guard mask != 0, text.utf8.count <= 160 else { return false }
        let w = tokens17(text)
        guard w.count >= 4, !w.contains(where: { forms[$0] != nil }) else { return false }
        let de = mask & 15
        let en = mask & 48
        if de != 0 {
            let object = deModal.contains(w[0]) && w[1] == "ich"
            let subject = w.firstIndex(where: { $0 == "wenn" || $0 == "falls" })
            if object || subject != nil {
                let i = object ? 2 : (subject ?? 0) + 1
                guard i < w.count - 1 else { return false }
                let allowed: Int
                switch w[i] {
                case "er": allowed = object ? 0 : 1
                case "ihn": allowed = object ? 1 : 0
                case "sie": allowed = 10
                case "es": allowed = 4
                default: return false
                }
                var possible = de & allowed
                if !object, let verb = w.last {
                    if deSingular.contains(verb) { possible &= 7 }
                    if dePlural.contains(verb) { possible &= 8 }
                }
                return possible == 0
            }
        }
        if en != 0 {
            let object = enModal.contains(w[0]) && (w[1] == "i" || w[1] == "we")
            let subject = w.firstIndex(of: "if")
            guard object || subject != nil else { return false }
            let i = object ? 3 : (subject ?? 0) + 1
            guard i < w.count else { return false }
            let allowed: Int
            switch w[i] {
            case "it": allowed = 16
            case "they": allowed = object ? 0 : 32
            case "them": allowed = object ? 32 : 0
            default: return false
            }
            var possible = en & allowed
            if !object && i + 1 < w.count {
                if enSingular.contains(w[i+1]) { possible &= 16 }
                if enPlural.contains(w[i+1]) { possible &= 32 }
            }
            return possible == 0
        }
        return false
    }
    private static let roles: [Relation] = """
0|blätter blättern keimling keimlinge keimlingen leaves pflanze pflanzen plant plants roots seedling seedlings setzling setzlinge setzlingen shoots sprouts triebe trieben wurzeln|droop droops eingehen eingeht faulen fault moldy mouldy rot rots schimmeln schimmelt vertrocknen vertrocknet welken welkt wilt wilts wither withers einkürzen beschneiden prune transplant umpflanzen
0|blumenerde boden compost erde kompost soil substrate|austrocknen austrocknet damp dried dries dry durchnässt feucht nass soggy trocken trocknen trocknet wet
1|abfahrt anschluss anschlusszug connection departure service train trains verbindung zug züge zügen|abgesagt ausfällt canceled cancelled delayed entfällt late overdue verspätet verspätung verzögert
2|cards flashcards karteikarten lernkarten lernstoff material notes notizen revision stoff vokabelkarten|adjust alter anpassen change modify practice practise rehearse repeat review revise trainieren verändern wiederhole wiederholen ändern üben überarbeiten sortieren ordnen sort organize organise
3|akkorde akkorden chords chorus harmonies melodie melody noten notes refrain tune töne tönen|abspielen perform play practice practise rehearse repeat replay retune review revise spielen trainieren transponieren transpose vorspielen wiederhole wiederholen üben transpose transponieren
4|antagonist character characters figur figuren hauptfigur nebenfigur protagonist protagonisten villain|disappear disappears fehlen fehlt gone missing vanish vanishes verschwinden verschwindet
4|akt dialog dialoge dialogue drehbuch ending handlung plot scene scenes screenplay script szene szenen|cut erneuern extend kürzen renew revise rework rewrite shorten trim trimmen umformulieren umschreiben verkürzen verlängern verlängert überarbeiten
5|camera kamera lens lenses linse linsen objektiv objektiven|ausfällt austauschen blurred blurry broken defekt erneuern ersetzen exchange fails fuzzy kaputt malfunctions replace soft stops streikt swap tauschen unscharf unschärfe versagt verschwimmt verschwommen wechseln
5|aperture blende brennweite focus fokus schärfe shutter|adjust alter anpassen blurred blurry change fuzzy modify revise soft unscharf unschärfe verschwimmt verschwommen verändern ändern überarbeiten
6|clip clips markers schnitt spur spuren timeline tonspur track tracks transitions videospur videospuren übergang übergänge|bewegen cut erneuern extend kürzen move relocate renew reposition shift shorten trim trimmen verkürzen verlagern verlängern verlängert verschieben versetzen lock sperren unlock entsperren
7|bread brot crust dough hefe kruste sauerteig teig yeast|ansteigt austrocknen austrocknet damp dried dries dry durchnässt feucht increases nass rise rises rising soggy steigen steigt trocken trocknen trocknet wet zunehmen zunimmt
8|mond monde monden moon moons orbit planet planeten planets stars sterne sternen umlaufbahn|drehen dreht kippt rotate rotates rotieren rotiert spin spins tilted turn turns revolve revolves
9|brake brakes bremsbeläge bremse bremsen chain hinterrad kette pedal pedale pedals reifen tire tires tyre tyres vorderrad wheel wheels|austauschen blockiert erneuern ersetzen exchange feststeckt hakt jam jams klemmt quietschen quietscht replace rub rubs schleifen schleift squeak squeaks steckt sticks stuck swap tauschen wechseln repair reparieren
10|ebbe flut gezeiten tide tides waves wellengang|abnimmt ansteigt decreases drop drops fall falls fällt increases nachlässt rise rises rising sinken sinkt steigen steigt subsides zunehmen zunimmt
10|coral korallen korallenriff reef reefs riff|disappear disappears fehlen fehlt gone missing vanish vanishes verschwinden verschwindet
11|bowl clay gefäß glasur glasuren glaze glazes henkel pottery schale ton|austrocknen austrocknet break breaks brechen bricht crack cracks dried dries dry reißen reißt snap snaps trocken trocknen trocknet zerbricht
12|mic microphone microphones mikro mikrofon mikrofone mikrofonen|ausfällt austauschen bewegen broken crackles defekt erneuern ersetzen exchange fails hiss hisses kaputt knistern knistert malfunctions move noisy rauschen rauscht relocate replace reposition shift stops streikt swap tauschen verlagern versagt verschieben versetzen wechseln
12|gain lautstärke level levels pegel volume|adjust alter anheben anpassen boost change decrease drosseln erhöhen increase lower modify raise reduce reduzieren revise senken steigern verringern verändern ändern überarbeiten
13|lamp lampe lampen lamps lights reflector reflektor scheinwerfer scheinwerfern softbox spotlight|ausfällt austauschen bewegen broken defekt erneuern ersetzen exchange fails flackern flackert flicker flickering flickers flimmern flimmert kaputt malfunctions move relocate replace reposition shift stops streikt swap tauschen verlagern versagt verschieben versetzen wechseln
14|fog gewitter nebel rain regen schnee snow storm temperatur temperature temperaturen temperatures wind windböen|abnimmt ansteigt decreases drop drops fall falls fällt increases nachlässt rise rises rising sinken sinkt steigen steigt subsides zunehmen zunimmt
15|faden garn nadel nadeln needle needles nähte nähten seams stitches thread|austauschen blockiert break breaks brechen bricht crack cracks erneuern ersetzen exchange feststeckt hakt jam jams klemmt reißen reißt replace snap snaps steckt sticks stuck swap tauschen wechseln zerbricht
16|blocking inszenierung probe proben rehearsal rehearsals|delay postpone practice practise rehearse repeat reschedule review revise trainieren verlegen verschieben vertagen wiederhole wiederholen üben
17|audition auditions callback callbacks casting rückruf vorsprechen|abgesagt ausfällt canceled cancelled delay entfällt postpone practice practise rehearse repeat reschedule review revise trainieren verlegen verschieben vertagen wiederhole wiederholen üben
18|drehgenehmigung erlaubnis genehmigung permission permit permits|ablaufen abläuft disappear disappears erneuern expire expired expires extend fehlen fehlt gone invalid lapses missing renew ungültig vanish vanishes verfallen verfällt verlängern verlängert verschwinden verschwindet
19|drehplan drehtag drehtage drehtagen schedule schedules tagesdisposition timetable zeitplan|adjust alter anpassen change delay delayed late modify overdue postpone reschedule revise verlegen verschieben verspätet verspätung vertagen verzögert verändern ändern überarbeiten
20|costume costumes garderobe kleidung kostüm kostüme kostümen outfit outfits wardrobe|adjust alter anpassen austauschen change eng erneuern ersetzen exchange fit fits locker loose modify passen passt replace revise sitzen sitzt swap tauschen tight verändern wechseln ändern überarbeiten
21|einzelbilder frames inbetweens keyframe keyframes schlüsselbilder schlüsselbildern zwischenbilder|bewegen disappear disappears fehlen fehlt gone missing move relocate reposition shift vanish vanishes verlagern verschieben verschwinden verschwindet versetzen
21|animation bewegung movement|jerky jumps ruckelt springt stockt stutter stutters
22|mask maske masken masks|bewegen drift drifts enlarge move relocate reposition resize scale shift shifts shrink skalieren slips vergrößern verkleinern verlagern verrutschen verrutscht verschieben versetzen wandert
22|compositing greenscreen keying tracking|ausfällt broken defekt fails flackern flackert flicker flickering flickers flimmern flimmert kaputt malfunctions stops streikt versagt
23|contract licence license lizenz lizenzvertrag rechte rechten rights|ablaufen abläuft erneuern expire expired expires extend invalid lapses renew ungültig verfallen verfällt verlängern verlängert
23|kinostart premiere release|abgesagt ausfällt canceled cancelled delay entfällt postpone reschedule verlegen verschieben vertagen
24|app application code function functions funktion funktionen loop loops program programm schleife schleifen|adjust alter anpassen ausfällt broken change defekt fails kaputt malfunctions modify revise stops streikt versagt verändern ändern überarbeiten
24|value values variable variablen variables wert werte|adjust alter anpassen change disappear disappears fehlen fehlt gone missing modify revise vanish vanishes verschwinden verschwindet verändern ändern überarbeiten
25|font fonts layout logo schrift schriftart schriftarten typeface typography|adjust alter anpassen austauschen change enlarge erneuern ersetzen exchange modify replace resize revise scale shrink skalieren swap tauschen vergrößern verkleinern verändern wechseln ändern überarbeiten
26|broth brühe sauce soup soße stock suppe|boil boiling boils kochen kocht siedet
27|geschwindigkeit lauftempo pace speed tempo|adjust alter anheben anpassen boost change decrease drosseln erhöhen increase lower modify raise reduce reduzieren revise senken steigern verringern verändern ändern überarbeiten
27|intervalle intervallen intervals lauftraining training workout|cut erneuern extend kürzen practice practise rehearse renew repeat review revise shorten trainieren trim trimmen verkürzen verlängern verlängert wiederhole wiederholen üben
28|backpack gepäck luggage pack rucksack rucksäcken|austauschen erneuern ersetzen exchange heavier heavy replace schwer schwerer swap tauschen wechseln weigh weighs wiegen wiegt
28|hike hikes route trail wanderung wanderungen wanderweg|cut delay erneuern extend kürzen postpone renew reschedule shorten trim trimmen verkürzen verlegen verlängern verlängert verschieben vertagen
29|aussprache grammar grammatik pronunciation verben verbs vocabulary vokabeln words wörter|practice practise rehearse repeat review revise trainieren wiederhole wiederholen üben
30|blade klinge saw säge sägeblatt|austauschen blockiert break breaks brechen bricht crack cracks erneuern ersetzen exchange feststeckt hakt jam jams klemmt reißen reißt replace snap snaps steckt sticks stuck swap tauschen wechseln zerbricht
31|bauern bishop dame figur king knight könig läufer pawn piece queen rook springer turm|angegriffen attacked bedroht bewegen endangered gefährdet move relocate reposition shift threatened verlagern verschieben versetzen
""".split(separator: "\n").map { line in
        let p = line.split(separator: "|")
        return Relation(domain: Int(p[0])!, nouns: Set(p[1].split(separator: " ").map(String.init)),
                        predicates: Set(p[2].split(separator: " ").map(String.init)))
    }
    private static let extras = Set("above afterwards again already anderem become becomes beide beiden below bereits bisherige bisherigen both completely darf directly direkt dürfte eigene eigenem eigenen einmal einzeln ersten etwas even früher ganz getting größere größeren he her heute him häufig i ihm ihn ihr immediately in instead jungem jungen junger just keep keeps kleine kleinen könnte langsam letzte letzten manchmal mehr meine meinen morgen much muss müsste nachher neuem neuen nochmals normalem often one opening plötzlich rather separately she slightly slowly sofort soll sollte sometimes sooner später starkem starken start starts streaming stärkerer suddenly them three today together tomorrow too two underneath uns us usual viel vorher weitere weiteren weiterer wieder würde yet zusammen zweite zweiten öfter".components(separatedBy: " "))
    private static let modal = Set("can i|could i|should i|may i|can we|should we|kann ich|soll ich|darf ich|muss ich|könnte ich|sollte ich".components(separatedBy: "|"))
    private static let condition = Set("what happens|was passiert|wie wäre|geht das|would it|would that|was wenn|how would|what would".components(separatedBy: "|"))

    private static let incidental = Set("afterward afterwards again already also anschließend auch bald before bereits bitte carefully danach dann directly direkt early einzeln erneut etwas eventually eventuell first früher gelegentlich gemeinsam gently gerade gleich heute immediately immer independently individually initially instead jetzt just langsam later leicht manchmal manually morgen noch nochmal nochmals now oft often overnight perhaps please plötzlich probeweise quickly safely schnell schon separat separately slightly slowly sofort sometimes soon später stattdessen still suddenly temporarily then today together tomorrow tonight unabhängig vielleicht vorerst vorher vorsichtig weiter weiterhin wieder zuerst zunächst zusammen zusätzlich übermorgen".components(separatedBy: " "))
    private static let canonical: [String:String] = [
            "abändern": "ändern",
            "austauschen": "ersetzen",
            "auswechseln": "ersetzen",
            "einkürzen": "kürzen",
            "erneuern": "ersetzen",
            "herunterskalieren": "verkleinern",
            "hochskalieren": "vergrößern",
            "modifizieren": "ändern",
            "prolong": "extend",
            "relocate": "reposition",
            "rescale": "resize",
            "revisit": "review",
            "substitute": "replace",
            "truncate": "shorten",
            "tweak": "modify",
            "umplatzieren": "verschieben",
            "wiederauffrischen": "wiederholen"
    ]
    // Use the head of an adjacent English compound only inside the confirmed domain.
    private static func focus(_ original: String) -> Set<String> {
        let w = tokens17(original)
        let idx = w.indices.filter { forms[w[$0]] != nil }
        if idx.count == 2, idx[1] == idx[0] + 1,
           let a = forms[w[idx[0]]], let b = forms[w[idx[1]]],
           (a & 48) == 16, (b & 48) != 0 { return [w[idx[1]]] }
        return Set(w)
    }

    private static let adjuncts = Set("täglich zwischendurch regelmäßig radikal downwards upwards backwards rückwärts selbst myself mehrfach routinely daily periodically".components(separatedBy: " "))
    private static func implied(_ tokens: [String], _ domain: Int, _ frame: Frame) -> Bool {
        guard (1...3).contains(frame.depth), frame.agreement != 0, let id = frame.role,
              roles[id].domain == domain else { return false }
        var w = tokens.filter { !incidental.contains($0) && !adjuncts.contains($0) }
        if w.count == 5 && ["and","und"].contains(w[0]) && (enModal.contains(w[1]) || deModal.contains(w[1])) { w.removeFirst() }
        if w.count == 6 && w.suffix(2) == ["every","morning"] { w.removeLast(2) }
        guard w.count == 4, tokens.count - w.count <= 3,
              !mismatch(w.joined(separator: " "), frame.agreement) else { return false }
        let en = (frame.agreement & 48) != 0
        let de = (frame.agreement & 15) != 0
        let action: String
        if en && enModal.contains(w[0]) && ["i","we"].contains(w[1]) && ["it","them"].contains(w[3]) {
            action = w[2]
        } else if de && deModal.contains(w[0]) && w[1] == "ich" && ["ihn","sie","es"].contains(w[2]) {
            action = w[3]
        } else if en && w[0] == "what" && w[1] == "if" && ["it","they"].contains(w[2]) {
            action = w[3]
        } else if de && ["und","was"].contains(w[0]) && ["wenn","falls"].contains(w[1]) && ["er","sie","es"].contains(w[2]) {
            action = w[3]
        } else { return false }
        let predicates = roles[id].predicates
        return predicates.contains(action) || predicates.contains(canonical[action] ?? action)
    }
    private static func role(_ item: Request, _ vector: [Double]) -> Int? {
        guard item.resolvedByContext, case .standard(let original) = item.work.turn.decision else { return nil }
        let words = focus(original)
        let ids = roles.indices.filter { !roles[$0].nouns.isDisjoint(with: words) &&
            similarity(domains[roles[$0].domain].vector,vector) >= 0.80 }
        return ids.count == 1 ? ids[0] : nil
    }
    private static func transfer(_ tokens: [String], _ domain: Int, _ previous: Int?) -> Bool {
        let start = tokens.prefix(2).joined(separator: " ")
        guard modal.contains(start) || condition.contains(start) || openings.contains(start) || openings.contains(tokens[0]) else { return false }
        let words = Set(tokens)
        let content = words.subtracting(functional).subtracting(qualifiers).subtracting(modifiers).subtracting(extras)
        let ids = roles.indices.filter { !roles[$0].nouns.isDisjoint(with: words) }
        let matching = ids.filter { roles[$0].domain == domain }
        if !ids.isEmpty && matching.count != 1 { return false }
        guard let id = matching.first ?? previous else { return false }
        let row = roles[id]
        guard row.domain == domain, content.isSubset(of: row.nouns.union(row.predicates)) else { return false }
        let action = !words.isDisjoint(with: row.predicates)
        if ids.isEmpty { return action && !words.isDisjoint(with: pointers.union(["he","she","him","her"])) }
        return action || !modal.contains(start)
    }
    private static let relations: [Relation] = """
0|wurzeln blätter blättern keimlinge keimlingen triebe trieben pflanzen setzlinge setzlingen roots leaves seedlings shoots plants|welken faulen wachsen vertrocknen wilt rot droop grow
0|blumenerde erde kompost soil compost|austrocknet trocknet dries wet damp
1|anschluss anschlusszug zug züge zügen abfahrt verbindung train trains departure connection|ausfällt verspätet verpasst verpasse delayed cancelled late miss
2|lernkarten karteikarten vokabelkarten flashcards notes revision|wiederholen sortieren vergesse review forget revise
3|akkorde akkorden töne tönen melodie refrain oktaven chords notes chorus melody|spielen transponieren klingen play transpose sound
4|figur figuren nebenfiguren hauptfigur antagonist protagonist characters character villain|stirbt verschwindet dies disappears
4|handlung szene szenen akt scene scenes plot ending|umschreiben kürzen rewrite rewriting shorten
5|objektiv objektiven linse fokus blende brennweite lens lenses focus aperture shutter|unscharf beschlägt fokussiert blurry fogs soft
6|videospur videospuren tonspur spur spuren zeitleiste clips übergänge übergängen timeline track tracks transitions clips markers|verschieben kürzen schneiden sperren move trim split lock
7|teig sauerteig hefe brot kruste dough yeast crust bread|aufgeht klebt ruht rises rise sticks sticky
8|planet planeten mond monde monden sterne sternen umlaufbahn planet planets moon moons stars orbit|rotiert drehen sichtbar rotates visible tilted
9|reifen hinterrad vorderrad bremsen bremsbeläge bremsbelägen kette tyre tyres tire tires wheel brakes chain|wechseln quietscht schleift platzt replace squeaks slips flat
10|korallen korallenriff riff gezeiten ebbe flut wellengang tides tide reefs reef coral waves|steigt fällt bleicht rises drops bleaches
11|ton glasur glasuren brennofen brennen henkel henkeln kiln glaze glazes clay firing|reißt bricht trocknet cracks breaks dries
12|mikrofon mikrofonen mikrofone pegel lautstärke hall gesang microphone microphones mic volume echo vocals|rauscht übersteuert verzerrt clips distorts hisses
13|scheinwerfer scheinwerfern lampen lampe schatten aufheller reflektor shadows reflector lamp lamps softbox|flackert blendet flickers harsh
14|regen schnee wind windböen gewitter nebel temperaturen forecast rain snow wind storm fog temperatures|zunimmt nachlässt aufzieht stops clears increases freezes
15|nadel nadeln garn faden nähte nähten saum needle needles thread stitches seams hem|reißt bricht klemmt breaks snaps jams
16|regieanweisungen probe proben inszenierung schauspieler rehearsal rehearsals blocking actors entrance|wiederholen improvisieren repeat rehearse rehearsing improvise
17|vorsprechen besetzung rückruf bewerber kandidaten audition auditions tapes callback callbacks candidates|absagt ablehnt cancels declines
18|drehort drehorte drehorten motivsuche drehgenehmigung genehmigung permits permit location locations|abläuft fehlt expires denied
19|drehplan drehtage drehtagen drehtag tagesdisposition drehzeit zeitplan schedule schedules timetable|verschieben verschiebt verzögert slips delayed reschedule
20|kostüm kostüme kostümen kostümprobe kleidung garderobe wardrobe costume costumes outfits|passt sitzt ändern fits matching alter
21|keyframes schlüsselbilder schlüsselbildern einzelbildern zwischenbildern keyframe inbetweens frames|fehlen ruckelt verschieben missing move stutters
22|greenscreen masken maske compositing tracking keying greenscreens masks mask|flimmert verrutscht flickers drifts
23|verleih premiere vertrieb filmfestival festivals rechten lizenz rights premiere festival distribution license|abläuft verlängern expires renew
24|schleife schleifen variablen funktion funktionen code loop loops variable variables function functions|fehlt abstürzt hängt leer missing crashes fails empty
25|schriftart schriftarten schrift farbpalette logo layout typeface font fonts palette typography|skalieren ändern vergrößern resize change scale
26|gemüsebrühe brühe soße suppen suppe nudeln sauce pasta soup stock broth|gerinnt kocht versalzen splits boils salty
27|dauerlauf lauftraining lauftempo intervallen intervalle pace intervals marathon sprint|steigern reduzieren erhöhen langsamer increase reduce slow
28|rucksack rucksäcken wanderung wanderungen wanderweg gipfel trail trails backpack hike hikes summit|wiegt schwer weighs heavy steep
29|aussprache vokabeln verben grammatik pronunciation vocabulary verbs grammar|üben wiederholen lernen practise practice review
30|säge sägeblatt holzverbindung maserung schleifpapier saw blade grain joint sandpaper|klemmt stumpf splittert jams dull splinters
31|läufer springer dame könig bauern turm rochade bishop knight queen king pawn rook|gefesselt bedroht geschlagen pinned attacked captured
""".split(separator: "\n").map { line in
        let parts = line.split(separator: "|")
        return Relation(domain: Int(parts[0])!, nouns: Set(parts[1].split(separator: " ").map(String.init)),
                        predicates: Set(parts[2].split(separator: " ").map(String.init)))
    }
    private static let modifiers = Set("after again already alten andere anderem anderen anderer another are at auf aus be before bei beiden black bleibt both can color colour connecting could dabei dafür dann davon dazu dickerem different dritten during dünnen einem einen einer entfernen er falls faster feuchtem feuchten fewer finer freezing fresh frischen frischer from front ganz get gets größeren happen happens he heavier here higher hohen hotter ihn immer into is ist kann kleineren kurzen könnte langen langsameren larger later less longer lower längeren may mehr mir more nach nested neuen niedrigen night noch now nächsten of older on only other over overnight own passiert really rear schon schwarzen second sehr she shorter should sich sie sind slower smaller soll später starken still teuren them then there they thicker thinner third tonight too under unter verschachtelten very von vor was we wechsel weißen weniger wenn were white wieder wiederholen wird would während wäre young zu zuerst zweiten über".components(separatedBy: " "))
    private static let pointers = Set("er sie es ihn das die it they them that those".components(separatedBy: " "))
    private static func aspect(_ item: Request) -> Int? {
        guard item.resolvedByContext, case .standard(let original) = item.work.turn.decision else { return nil }
        let words = Set(original.lowercased().precomposedStringWithCanonicalMapping.split { !$0.isLetter }.map(String.init))
        let ids = relations.indices.filter { !relations[$0].nouns.isDisjoint(with: words) }
        return ids.count == 1 ? ids[0] : nil
    }
    private static func relates(_ tokens: [String], _ domain: Int, _ previous: Int?) -> Bool {
        let words = Set(tokens)
        let opening = tokens.prefix(2).joined(separator: " ")
        guard openings.contains(tokens[0]) || openings.contains(opening) ||
            ["was passiert","wie wäre","geht das","würde das","kann ich","should i","can i","would it","what happens","could i"].contains(opening) else { return false }
        let content = words.subtracting(functional).subtracting(qualifiers).subtracting(modifiers)
        let ids = relations.indices.filter { !relations[$0].nouns.isDisjoint(with: words) }
        guard ids.count <= 1, let id = ids.first ?? previous else { return false }
        let row = relations[id]
        guard row.domain == domain, content.isSubset(of: row.nouns.union(row.predicates)) else { return false }
        let predicate = !words.isDisjoint(with: row.predicates)
        if ids.isEmpty { return predicate && !words.isDisjoint(with: pointers) }
        return predicate || !["kann ich","should i","can i","could i"].contains(opening)
    }
    private static let stems = """
balco* balcony balko* balkon blatt* blattspitzen blume* blumentopf blätt* blätter compost dünge* dünger flowe* gieße* gießen grow herbs jungp* jungpflanzen keiml* pflan* pflanze plant* plants repot roots sapli* schlapp seedl* seedlings seeds setzl* setzlinge soil staud* stauden tomaten tomatoes umtop* umtopfen watering wurze* wurzeln zimme* zimmerpflanze
abfah* abfahrt ankun* ankunft anschluss bahns* bahnsteig boarding booke* booked carri* carriage commu* conne* connection departure departures express fahrk* fahrkarten fehlt fährt gleis minuten platform railw* railway regio* reser* reserve reservierung service sitzp* sitzplatz ticket umste* umsteigen umsti* umstieg versp* verspätung wagen welchem zugve*
assig* assignments coursework einpr* einprägen exams finals flashcards forge* forgetting gedäc* gedächtnis homew* homework karte* karteikarten klaus* klausur klausuren konze* konzentration lectu* lecture lernk* lernkarten lernp* lernplan lernpläne memor* notiz* notizen prüfungen prüfungsstoff revis* revision university verge* vergessen vorle* vorlesung whole zwischenprüfung
akkor* akkorde akkorden arpeg* arpeggios bass chord* chords choru* chorus drums eingä* finge* gloom* gloomy guita* guitar harmo* lied lyric* lyrics melod* melodie melody mitsi* mitsingen noten* ohrwu* ohrwurm oktav* oktaven refra* refrain rhythm scale* scales strop* strophe tonar* tonart tonle* tonleiter tune töne verse
antag* antagonist bösew* bösewicht clear* clearer deute dialog drama* erzäh* erzählen flashback handlung held konfl* konflikt monol* plot prota* protagonist revea* reveal rückb* rückblende schreibe screenplay spann* spannung spannungsbogen story* storyline storylines suspe* suspense twist wendu* wendung überr* überraschende
apert* aperture autof* bilde* bilder blurr* blurry brennweite exposure focal focus fokus foto grain* grainy körni* körnig linse nahau* nahaufnahme objektiv photos pictures portrait schärfentiefe senso* sensor sharp shutt* shutter unsch* unscharf verschlusszeit verschwommen verwa* wenig zoom
clip clips cuts disso* dissolve einstellungen kürze* kürzen lücke picture schnitte schnittprogramm seque* sequence splic* splice sync transition transitions trimm* trimmen trimming video* videospuren zeitl* zeitleiste überb* überg* übergang übergänge übergängen
backe* backen backz* backzeit bake batte* batter brot brötc* brötchen butte* butter cake collapse crust dense dough flour hefe knead knete* kneten krume krust* kruste kuche* kuchen loaf middle mitte muffi* muffins oven rise risin* rising sauer* sauerteig sourd* sourdough teig yeast
aster* asteroid const* constellations erscheint funkeln galax* galaxy glow groß himmelskörper jupit* jupiter leuchtende meteo* mond moons nachthimmel orbit orbits planeten planets satel* satur* star sternbild trave* travel umlau* welta* weltall
brake* brakes brems* bremse bremsen chain downh* downhill gears greas* grease handlebars hinterrad kette kette* lenke* lenker pedal* pedale pedals punct* rear reife* reifen saddl* saddle satte* sattel schalten schaltung shifting spokes springt tire tube tyre tyres uphil* uphill wheels wobble
beach brand* brandung coast* coastline coral curre* currents ebbe farth* farther flut küste meeresspiegel meerw* offsh* offshore reced* reef retre* retreat sandb* sandbank seawa* seawater shore shore* shoreline stron* ström* strömung surf tide verändern waves
bowl bowls brennen brennofen brennöfen bubbl* clay cracking cracks cups dries dryin* drying firin* firing glasu* glasur glaze glaze* glazed glazes handle handm* handmade henke* henkel kiln potter risse schale sprün* sprünge tasse trocknen töpfern vase
blech* blechern brumm* brummen buzzi* buzzing crackle dumpf* echo equalizer frequ* geräu* geräusche headp* headphones hear hiss hören kopfh* lauts* lautstärke level* levels mikro mikros misch* muffl* muffled nachhall pegel rausc* rauschen recording rever* reverb sprec* störg* störgeräusche vocal* vocals voice
aufhe* ausgeleuchtet ausle* ausleuchten brigh* bright brightness dark diffu* diffuser evenl* evenly face farbt* farbtemperatur fill gesic* gesicht glanz glare glass* glasses helli* helligkeit highl* highlights illum* lampe lampe* lampen lichtquelle lichtquellen reflection reflector reflektor reflektoren schat* schatten schei* scheinwerfer schlagschatten shado* shadow shadows softb* softbox softe* soften spieg* spiegelung spotl* spotlight stirn weich*
clear frost gewit* gewitter heavy mitne* mitnehmen rain rainc* raincoat regenschirm schir* schirm showers skies storm storm* storms sturm tempe* temperature temperaturen thund* thunderstorm umbre* umbrella vorhe* vorhersage waterproof wetterbericht woche* wochenende wolken
denim einnä* einnähen elast* fabric faden frayi* fraying fäden garn knopf linen linin* lining loose nadel naht needl* needle needles nähma* nähmaschine nähte nähte* nähten reißv* reißverschluss saum seam seams stich* stitc* stitch stoff* stret* stretch tailo* thread unrav* unravel wasch* waschen zippe* zipper
actin* acting anwei* anweisungen coax darstellern delivery emoti* emotion ensem* ensemble expression facia* facial gesti* gestik gestu* gesture improvisation insze* inszenierung mimik performance probe probe* proben regieanweisung regisseur rehearsals rehearse restr* restrained spiel stagi* staging streiten wirku* wirkung währe* während zeige* zeigen
agent* agentur applicant applicants auswa* auswahl beset* besetzen besetzung bewer* bewerbern bewerbung callb* callback callbacks candi* demob* demoband einla* handy* handyvideo heads* headshot lade leute neben* nebenrolle performer send shortlist showr* showreel talen* talent tape vorsp* vorsprechen young* younger
aband* abandoned access außendreh building court* courtyard drehg* drehgenehmigung drehgenehmigungen drehplatz erlau* erlaubnis exter* exterior facto* factory gebäu* gebäude gelän* gelände geneh* genehmigung genehmigungen innen* motivsuche owns permission permissions permits premises priva* prope* property public studio wareh* warehouse zugan* zugang
break* breaks calen* calendar callt* calltime dauer deadl* deadlines dispo* drehbeginn drehschluss drehtage drehz* extra princ* principal produ* production resch* reschedule schedules scheduling setup* setups termine times wrap
anpro* anprobe anzie* anziehen anzug cloth* clothes clothing hochzeitsszene kleid* kleider kleidung kostümwechsel mante* mantel older outfi* outfit outfits spare trage* tragen wear worn
animate animi* animieren animierte ball bewegungen bewegungsablauf blinz* blinzeln bounc* bounce bouncing carto* cartoon cycle einze* einzelbilder flüss* gelen* gezeichnete heavi* heavier hüpfe* hüpfen interpolation joint* joints keyfr* keyframes loop motio* motion natür* natürlich posen poses riggi* rigging schlüsselbilder skele* walk zeich*
composited compositing digit* digital digitally effec* effects effek* effekten explo* explosion freis* fring* fringe geome* green* greenscreen halterung kabel kante* kanten mask maske nachträglich particles partikel persp* post rauch* reali* realistic rende* rendering retus* retuschieren rotos* shader sicherheitsseil simul* simulation smoke stunt* textu* verschwinden visua* visual wires
abroa* abroad ausla* ausland auswertung cinem* cinema cinemas distributor distributors fertigen festival filmstart kino kinos kinostarts leinw* leinwand licen* movie premiere publikum relea* release screening screenings shown strea* streaming submi* theat* theaters theatrical verka* verkaufen verle* verleih vertrieb veröf* veröffentlichung vorfü* vorführung vorst* vorstellungen
abstu* absturz algor* anwen* anwendung application aufhä* beheb* bugs code compi* compiler crash debug debug* debugging error* errors excep* funct* function funktionen loops melde* meldet metho* methoden methods neste* nested param* parameter parameters program programm quell* quellcode reagi* reagiert speichern startup synta* syntax tests varia* öffne* öffnen
abstä* abstände actio* action bedie* bedienung benut* bildschirm easie* easier farbp* farbpalette font fonts gesta* gestalten headl* headline homep* homepage layou* layout lesba* lesbar logo menu menü mobil* mobile navig* navigate navigation pair palet* palette passe proto* reada* readability scan schrift schriftart schriftgrößen spaci* spacing startseite symbo* symbole typef* typefaces typografie visit* visitors
cook dinne* dinner dish essen garli* garlic gewür* ingre* ingredients knobl* knoblauch lefto* leftover leftovers mahlz* onion* onions pfann* pfanne reis reste rette* rice salz sauce sauce* sauces seasoning skill* skillet soup spice* spices thick* thicken topf würze* würzen zutat* zutaten zwieb* zwiebeln
atem ausda* ausdauer break breat* breath distance distances durch* durchhalten endur* endurance kilom* kilometer kondi* kondition laufs* maint* maintain meter* metern mile miles pace race runne* sprint stami* stamina strecke strid*
absti* abstieg alpen anstieg aufst* aufstieg aussi* aussichtspunkt berge* bergen bergh* berghütten boots cabin climb desce* descent hikes hikin* hiking hütte mehrt* mountains paths route steil steil* summi* summit trail trail* trails trekk* trekking unterwegs wanderweg wanderwege übern* übernachten
adjec* adjective akzen* akzent artic* article aussp* aussprache conju* conjugate conjugation deuts* diale* endings endun* endung english franz* germa* german here konju* languages mehrz* mehrzahl noun past plura* plural prese* present rede satzb* satzbau satze* satzende sentence tense tense* tenses verb verben verbs worts* wortstellung zeitform zeitformen
abschleifen beam boards bohre* brett bretter brettern carpe* chair dowel* dowels drill furni* furniture glatt glue hamme* hammer hobel holzbretter kratz* kratzer körnu* legs maser* maserung nails plank* planks rocki* rocking sandp* sandpaper schra* schrauben screw* screws säge sägen tisch* tischplatte tools wacke* wackelt werkz* wobbly wood woode* wooden workb* workbench
bauer* bauern bedro* bedrohtes bisho* bishop captu* capture check* checkmate chess* chesspiece dame eröff* eröffnung force gegne* gegner gewin* gewinne king knigh* knight knights könig könige legal mate matt oppon* opponent pawn pawns piece queen rocha* rochade rook schachfiguren schlagen springen springer turm
""".split(separator: "\n").map { Set($0.split(separator: " ").map(String.init)) }
    private static let openings = Set("and|and for|and on|and with|bei|bei den|does that|gilt|gilt das|how about|klappt|klappt das|und|und bei|und beim|und für|und mit|was ist|what about|what if|wie sieht".components(separatedBy: "|"))

    // Require two independent signals unless a learned continuation fits the active frame.
    private static func infer(_ tokens: [String], active: Int?) -> Int? {
        guard (3...16).contains(tokens.count), tokens.allSatisfy({ !$0.isEmpty && $0.allSatisfy { $0.isLetter } }) else { return nil }
        var votes = Set<String>()
        var winner: Int?
        for token in Set(tokens) where token.count >= 4 {
            let prefix = String(token.prefix(5))
            for i in stems.indices where stems[i].contains(token) || (token.count >= 6 && stems[i].contains(prefix + "*")) {
                if let prior = winner, prior != i { return nil }
                winner = i
                votes.insert(prefix)
            }
        }
        let continuation = openings.contains(tokens[0]) || openings.contains(tokens.prefix(2).joined(separator: " "))
        if votes.count >= 2 { return winner }
        guard let i = active, winner == i, continuation else { return nil }
        let content = Set(tokens).subtracting(functional).subtracting(qualifiers).subtracting(actions)
        return content.allSatisfy { vocabulary[i].contains($0) || stems[i].contains($0) ||
            ($0.count >= 6 && stems[i].contains(String($0.prefix(5)) + "*")) } ? i : nil
    }
    private struct Coverage {
        let terms: Set<String>
        let pairs: [Set<String>]
    }
    private static let coverage: [Coverage] = """
aphids blattläuse blumenerde düngen dünger gartenerde hortensien keimlinge mulch potting pruning seedlings slugs transplant|blätter gelb,blätter hängen,basilikum balkon,rosmarin schatten,leaves curling,leaves yellow,raised beds,basil windowsill,worms soil,roots soil
anschlusszug bahnreisen fahrkarten fernverkehr intercity railcard railways regionalexpress regionalzug schlafwagen umsteigen|ticket grenze,zug gleis,quiet carriage,train stops,train delayed,train reserve,train seats,train reservations,train board,train express,train station,train platform,ticket valid,board pass
exams finals flashcards karteikarten klausurstoff lernkarten lernplan lerntechnik midterms vorlesungen vorlesungsnotizen|definitionen behalte,jahreszahlen merke,exam revise,exam revision,memorise formulas,retain chapter,study plan,study exam,test recall,study finals
chorus dreivierteltakt gitarrensaiten gitarrensolo gitarrenunterricht guitar guitars harmonies harmony melody metronom metronome mitsingen refrain songwriting tonart|bass tune,rhythm swing,drum beats,bridge upbeat,hand piano,takt halten,takt finde
antagonisten backstory drehbuchseite handlungsbogen hauptfigur plotline protagonist screenplay screenwriting wendepunkt|szene konflikt,täter ende,plot twist,final twist,villain motive,villain motivation,scene script,reveal secret,character arc,opening scene
aperture autofocus autofokus brennweite focal gegenlicht schwenk schärfentiefe shutter telephoto verwackelte viewfinder weitwinkelobjektiv|hintergrund unscharf,augen scharf,eyes sharp,moving subject,freeze motion,motion blur,handheld shot,full zoom
editing filmschnitt jumpcut playhead schnittmarken timeline trimming videoschnitt videospur überblendung|trim clips,zeitleiste clips,clip duration,jump cut,remove pause,gap clips,video kürze,clips lücke,clips schneiden,playback cut,reverse clip
backform backofen biskuit brotkruste dough gebäck hefemenge hefeteig loaf muffins pastry pizzateig sourdough teig teigmenge yeast|kruste braun,crust glossy,crumb dense,bread rise,bread bake,cake sink,cake oven
asteroids astronauts galaxie galaxies galaxy jupiter meteor mondfinsternis mondlicht orbit planetary planeten planets sonnenfinsternis sternenhimmel umlaufbahn weltall|moon sky,moon horizon,moon earth,sunlight earth,black hole,light stars,sterne himmel,mond sonne,venus himmel,venus sichtbar,venus abend,venus morgen,venus sonne,venus mond,venus stern,venus planet,venus sky,venus sun,venus earth,venus visible,venus bright,venus horizon
bicycle cycling derailleur fahrradbremsen fahrradkette fahrradreifen gangschaltung handlebars pedals rennrad saddle sattel speichen|kette bergauf,kette springt,bremsen quietscht,chain rubbing,chain uphill,bike gears,bike frame,tyre pressure
coastline delfine dolphins ebbe gezeiten jellyfish korallen meerwasser quallen reef reefs seawater tidal tides wale|waves beach,waves shore,waves break,sea turtles,sea foam,crabs shore,krabben küste,wasser küste
brennofen ceramic ceramics glasur glazing kiln lederhart pottery steinzeug stoneware töpfern töpferscheibe|ton brennen,henkel risse,clay wheel,bowl firing,clay bowl,handle dries,pinholes mug
audio audiodatei headphones microphone mikrofon mikrofone pegel recorder soundproofing tonaufnahme tonaufnahmen tonmischung waveform windgeräusche|voice crackle,room echo,echo recording,channel louder,voice recording,noise recording,atem laut,stimme dumpf,hall reduzieren
backlight führungslicht lichtsetzung lighting reflector reflektor scheinwerfer softbox softboxes studiobeleuchtung studiolicht|schatten augen,schatten weich,reflexionen brille,light interview,fill light,soft shadows,lamp shadows,soften shadow
drizzle forecast gewitter hagel nebel rainfall schneeflocken snowfall thunder unwetter wetterbericht wetterradar wettervorhersage wolken|cold front,air pressure,grass wet,frost valley,storm clouds,gewitter sommer,sturm abzieht
bobbin nahtzugabe nähen nähmaschine puckering schnittmuster sewing stiche stitch stitches stitching stoffkante unterfaden|hem trousers,thread bunch,thread needle,shorten sleeve,stoff zuschneiden,stoff kante,naht repariere
darsteller directing improvise improvisieren inszeniere regie regieanweisungen rehearsals schauspielführung schauspielprobe|actors stand,actors performance,cast improvise,performance lead,direct actors,direct scene,blocking film,regie feedback,schauspielern anweisung
audition auditions callback callbacks castingliste castingrunde finalists komparsen rollenbesetzung selftape vorsprechen|casting call,casting director,cast extras,self tapes,demo reel,bewerber harmonieren,rolle besetze
drehgenehmigung drehort drehorte drehortsuche motivaufnahme motivbesichtigung motivsuche|film locations,filming location,scout locations,filming permit,location release,site visit,shoot shop,aufnahmen fußgängerzone,filmteam genehmigung
drehplan drehtag drehtage drehtermine produktionsplan tagesdisposition|shooting schedule,call sheet,filming days,crew breaks,arrival extras,between setups,timetable crew,szenen mittag,puffer umbauten,ortswechsel sonnenuntergang
costume costumes filmgarderobe filmmode kostümbild kostüme kostümentwurf kostümfundus kostümprobe wardrobe|outfit historically,identical jackets,shirts takes,age coat,kleidung figur,jacke gebraucht
animate animating animation animiere inbetweens keyframe keyframes schlüsselbilder schlüsselbildern stopmotion trickfilm zwischenpose|stop motion,walk cycle,bounce weightless,resting pose,arms swing,ball abfedern,gezeichneten figur
chromakey compositing greenscreen greenscreens keying rotoscoping trackingmaske vfx|green screen,sky replacement,fake reflections,cutout hair,wire footage,motion tracking,grüner saum,künstlichen himmel,kabel szene
auswertungsrechte distributors festivalpremiere filmverleih filmvertrieb kinostart theatrical|film festival,screening rights,streaming window,cinema run,festival screening,film premiere,film distribute,festival submissions,festivals erstaufführung,film kino,distribution film,distribution films,distribution documentary,distribution theatrical,distribution streaming,distribution cinema,distribution rights,distribution movies,distribution international,distribution festival,distribution independent
array coding compiler debug debugger endlosschleife kompiliert programmcode programmieren runtime rückgabewert softwaretests|loop returning,index range,value twice,optional types,app crash,parameter scope,programm fehler,liste leer,eintrag angezeigt,python program,python code,python programm,python programmiere,python function,python functions,python funktion,python skript,python compiler,python kompiliere,python importieren,python script,python coding,python debug,python lernen,python programming
farbpalette font fonts grafikdesign layout logo schriftart seitenlayout typeface typography visitenkarte weißraum|poster crowded,letters spacing,heading grid,headline stand,überschrift plakat,text hintergrund,symbole bündig
anbraten broth garlic gemüsebrühe knoblauch kürbissuppe onions pasta pfanne pfeffer pilze salzen saucepan simmer|reis topf,salz topf,topf anbrennen,rice burning,herbs add,herbs fresh,cream pan,tomato sauce
halbmarathon joggen jogging laufgeschwindigkeit laufschuhe lauftempo lauftraining marathon runners sprinting sprints|running shoes,walking breaks,negative split,final lap,last mile,pace race,kilometer pause,runden minuten
ascent aufstieg backpack descent gipfel hikers hiking ridge schraubkarabiner summit trailhead wandern wanderrucksack wanderschuhe wanderung wanderweg wegmarkierung|trail boots,path markers,muddy trail,trail mountain,hütte sonnenuntergang,markierung baum
akkusativ aussprache dativ grammar grammatik konjunktiv muttersprachler prepositions pronunciation verbs vocabulary vokabeln vowels|past perfect,word order,native speakers,language conversation,learn spanish,learn french,speaking german
ausrisse hartholz holzbearbeitung holzbretter holzleim holzplatte joinery plywood sandpaper schleifpapier schraubzwingen splintering sägeblatt verleime woodwork woodworking|sand wooden,wooden shelf,saw cuts,grit pine,board splitting,eiche schleifen,kante sägen,holz dübel
bishop checkmate chess damenopfer freibauern gambit pawn pawns rochieren rook schachbrett schacheröffnung schachmatt stalemate|king square,king attacked,passed pawn,knight fork,schwarz eröffnung,springer gabel,bauer schlagen,könig ziehen
""".split(separator: "\n").map { line in
        let parts = line.components(separatedBy: "|")
        return Coverage(terms: Set(parts[0].components(separatedBy: " ")),
            pairs: parts[1].components(separatedBy: ",").map { Set($0.components(separatedBy: " ")) })
    }
    private static let details = Set("abend additional afterwards alter anderen back beiden brighter colder current danach darker darunter darüber dicken dickeren different digital downstairs draußen drinnen dünneren einzelnen ersten evening extra festeren finer foreign freigelegten freitag friday frischen front früh früheren gemeinsamen gestern gleichen gleichzeitig größeren handgeschriebenen handwritten heavier heavy hellen heute hinteren incoming inner inside instead international internationalen jetzt kaltem kalten kleineren kürzeren larger last left leichteren letzten lighter linken local lokalen longer längeren matching meinen montag morgen morning multiple nachmittag nacht narrower next night nächsten oben open original outer outside overlapping rear rechten remaining return right schwarzen schweren schwereren selbst separate shallow side single sonntag spare späteren stärkeren sunday thicker thinner three today tomorrow tonight too two unten upstairs ursprünglichen verbliebenen vorderen warmen warmer weiteren weißen wetter wider yesterday zusätzlichen zwei übrigen".components(separatedBy: " "))
    private static func covered(_ words: Set<String>) -> Int? {
        guard words.count >= 3, words.isDisjoint(with: ["and","und","or","oder","between","zwischen","plus","versus","sowie"]) else { return nil }
        let matches = coverage.indices.filter { i in
            !words.isDisjoint(with: coverage[i].terms) || coverage[i].pairs.contains { $0.isSubset(of: words) }
        }
        return matches.count == 1 ? matches.first : nil
    }
    private static func continuation19(_ tokens: [String], _ domain: Int) -> Bool {
        guard openings.contains(tokens[0]) || openings.contains(tokens.prefix(2).joined(separator: " ")) else { return false }
        let content = Set(tokens).subtracting(functional).subtracting(qualifiers).subtracting(modifiers).subtracting(details)
        guard !content.isEmpty else { return false }
        return roles.contains { $0.domain == domain && content.isSubset(of: $0.nouns) }
    }
    // Quantized topic projections. Coordinate 32 collects out-of-domain evidence.
    private static let meaning: [String:[(Int,Int)]] = {
        let chunks = [
"""
aache* 1:66
aachen 1:66
aband* 18:75
abandoned 18:75
abdan* 32:62
abdankt 32:62
abend 14:57
abend* 10:32 26:37
abendessen 26:64
abends 10:54
abfah* 1:65
abfahrt 1:59 9:21
abfahrtszeit 1:64
abfed* 21:61
abfedern 21:61
abget* 10:66
abgetragen 10:66
abhol* 32:70
abholen 32:70
abküh* 11:62
abkühlen 11:62
ablau* 19:62
ablauf 19:62
aboar* 32:56
aboard 32:56
above 14:57
abroa* 23:49 32:19
abroad 23:49 32:19
abruf* 2:66
abrufen 2:66
absch* 30:49
abschleifen 30:77
abschluss 2:62
abschmecken 26:60
abspi* 12:62
abspielen 12:62
absta* 8:36 25:39
abstand 8:36 25:39
abste* 15:62
abstecken 15:62
absti* 28:75
abstieg 28:75
abstu* 24:79
absturz 24:79
abstä* 25:76
abstände 25:76
abstü* 24:67
abstürzen 24:67
abtei* 1:65
abteil 1:65
abwec* 3:67
abwechslung 3:67
abzie* 14:60
abzieht 14:60
accen* 29:74
accent 29:74
acces* 18:43 20:32
access 18:79
accessibility 25:65
accessible 18:62
accessoires 20:62
accessories 20:62
accessory 20:64
accou* 32:69
account 32:69
accur* 20:59
accurate 20:59
achte 17:38 18:37
acous* 12:62
acoustics 12:62
acros* 8:28 16:26 20:26
across 8:28 16:26 20:26
act 4:63
actin* 16:81
acting 16:81
actio* 25:77
action 25:77
actor 17:38 20:38
actor* 16:62
actors 16:62
actre* 17:62
actress 17:62
add 20:20 22:42 26:19
added 32:61
addin* 6:26 26:56
adding 6:26 26:56
addre* 32:72
address 32:72
adjec* 29:76
adjective 29:76
adjek* 29:65
adjektiv 29:65
adjus* 5:38 9:18 32:32
adjust 5:38 9:18 32:32
adopt* 32:58
adoptiere 32:58
adres* 32:62
adresse 32:62
adver* 17:60
advertise 17:60
affec* 5:19 10:23 32:35
affect 5:19 10:23 32:35
afloa* 32:60
afloat 32:60
after* 10:34 19:36
afternoon 10:34 19:36
again* 9:25 24:25 31:26
against 9:25 24:25 31:26
age 20:70
agenc* 17:55
agency 17:55
agent 23:61
agent* 17:72
agentur 17:72
ahead 1:33 23:38
air 14:67
airpo* 1:37 32:35
airport 1:37 32:35
aisle 1:63
akkor* 3:81
akkorde 3:80
akkorden 3:59
akkus* 29:62
akkusativ 29:62
akt 4:39 20:38
aktue* 1:36 19:35
aktuelle 1:62
aktuellen 19:60
akzen* 29:79
akzent 29:79
algen 10:65
algor* 24:76
algorithm 24:64
algorithmus 24:67
align* 25:68
alignment 25:68
alike 29:55
all 5:25 10:51
alle 19:59
alles 2:41 7:20 9:20
allow 19:73
allow* 18:28 31:53
allowed 18:28 31:53
alone 4:58
along 10:40 15:39
alpen 28:77
alpha* 32:57
alphabet 32:57
alpin* 28:61
alpine 28:61
als 8:20 13:39 18:21
alt 32:62
alte 18:62
alten 18:25 30:24 32:28
alter 20:60
alter* 27:39 32:32
alternate 27:67
alternating 32:54
altes 3:56
altit* 28:67
altitude 28:67
alufo* 32:56
alufolie 32:56
ambie* 12:36 13:37
ambience 12:62
ambient 13:64
anbri* 11:65
anbringen 11:65
ander* 31:18 32:34
andere 8:27 31:28 32:26
anderen 1:36 32:35
anders 29:34 32:39
andic* 26:61
andicken 26:61
anfan* 4:21 6:60
anfang 4:27 6:51
anfangssequenz 6:64
anfän* 27:67
anfänger 27:67
angab* 17:64
angaben 17:64
angeb* 26:67
angebrannten 26:67
angel* 32:63
angelaufenes 32:63
anger 16:62
angez* 24:58
angezeigt 24:58
angle 6:57
anima* 21:68 32:19
animate 21:82
animated 21:65
animation 21:61 32:25
animationen 32:50
animator 21:62
animi* 21:80
animiere 21:64
animieren 21:69
animierte 21:70
ankun* 1:73
ankunft 1:73
ankün* 23:67
ankündigen 23:67
anlei* 16:65
anleiten 16:65
annou* 23:69
announce 23:69
anord* 25:60
anordnung 25:60
anoth* 6:21 8:22 31:19 32:18
another 6:21 8:22 31:19 32:18
anpro* 20:75
anprobe 20:75
anrei* 32:55
anreise 32:55
ans 0:58
ansch* 1:82
anschluss 1:80
anschlusszug 1:62
ansic* 25:58
ansicht 25:58
ansti* 9:27 28:49
anstieg 9:27 28:49
anstr* 28:69
anstrengend 28:69
antag* 4:61
antagonist 4:61
anwei* 16:84
anweisung 16:79
anweisungen 16:76
anwen* 24:80
anwendung 24:80
anxie* 2:66
anxiety 2:66
anyon* 0:64
anyone 0:64
anzie* 20:70
anziehen 20:70
anzub* 26:60
anzubrennen 26:60
anzug 20:78
apert* 5:76
aperture 5:76
apoth* 32:55
apotheke 32:55
app 24:82
appea* 21:36 24:36
appear 24:61
appears 21:61
appli* 17:50 24:33
applicant 17:73
applicants 17:67
application 24:74
apply* 30:58
applying 30:58
appro* 18:35 23:37
approach 23:64
approve 18:60
arbei* 32:62
arbeitet 32:62
arc 4:65
argum* 16:59
argument 16:59
arme 21:60
arms 21:50
arpeg* 3:68
arpeggios 3:68
arran* 3:21 23:62
arrange 3:21 23:62
array 24:72
array* 24:62
arrays 24:62
arriv* 1:29 19:41
arrival 1:41 19:39
arrive 10:59
arrives 19:60
artic* 29:81
article 29:78
articles 29:70
artik* 29:73
artikel 29:73
ascen* 28:70
ascent 28:70
aspha* 27:60
asphalt 27:60
aster* 8:79
asteroid 8:74
asteroiden 8:65
astro* 8:76
astronauts 8:58
astronomie 8:63
astronomy 8:63
atem 12:26 27:52
ateml* 27:64
atemlos 27:64
attac* 11:36 31:36
attach 11:60 30:21
attack 31:61
attacked 31:74
atten* 17:36 25:35
attend 17:61
attention 25:59
attra* 23:66
attract 23:66
audie* 4:19 23:58
audience 4:19 23:58
audio 6:25 12:46
audio* 12:65
audiodatei 12:65
audit* 17:85
audition 17:83
auditioning 17:61
auditions 17:76
aufba* 19:76
aufbau 19:66
aufbauten 19:65
aufei* 32:59
aufeinander 32:59
aufga* 2:62
aufgaben 2:62
aufge* 7:62 15:18
aufgegangen 7:65
aufgehen 7:66
aufgeht 7:37 15:32
aufhe* 13:77
aufhellen 13:73
aufheller 13:62
aufhä* 24:74
aufhängen 24:67
aufhängt 24:59
aufkl* 14:64
aufklaren 14:64
auflö* 4:37 14:36
auflösen 14:61
auflösung 4:63
aufme* 25:60
aufmerksamkeit 25:60
aufna* 12:32
aufnahme 12:66
aufnahmeleiter 19:66
aufnahmen 5:39 18:40
aufnahmeprüfungen 32:60
aufne* 12:62
aufnehmen 12:62
aufst* 28:81
aufstieg 28:81
auftr* 16:65
auftritt 16:65
aufwä* 27:67
aufwärmen 27:67
aufzu* 32:61
aufzug 32:61
augen 13:47
augus* 0:38 8:36
august 0:38 8:36
ausda* 27:81
ausdauer 27:81
ausdr* 16:38 32:35
ausdruck 16:38 32:35
ausfr* 15:63
ausfransen 15:63
ausga* 24:66
ausgabe 24:66
ausge* 13:31 15:33
ausgefranste 15:73
ausgeleuchtet 13:69
ausgestanzt 32:62
ausla* 23:83
ausland 23:83
ausle* 13:75
ausleuchten 13:75
ausri* 25:27 30:48
ausrichtung 25:65
ausrisse 30:67
ausrü* 28:60
ausrüstung 28:60
aussa* 0:72
aussaat 0:72
aussc* 6:60
ausschnitt 6:60
ausse* 20:57
aussehen 20:57
aussi* 28:78
aussicht 28:63
aussichtspunkt 28:73
aussp* 29:84
aussprache 29:84
auswa* 17:80
auswahl 17:80
auswe* 2:34 23:50
auswendig 2:67
auswendiglernen 2:67
auswertung 23:76
auswertungsrechte 23:62
auswä* 17:73
auswählen 17:73
auszi* 32:63
ausziehen 32:63
autof* 5:80
autofocus 5:64
autofokus 5:76
autom* 24:53 32:24
automated 24:74
automatisch 32:58
autum* 32:56
autumn 32:56
außen 14:57
außen* 18:55 19:26
außenaufnahmen 19:62
außendreh 18:78
außer 27:61
avail* 19:65
availability 19:65
avoid 13:28 24:25 31:27
away 10:52 30:27
back 6:33 27:38
backb* 7:65
backblech 7:65
backd* 18:37 22:36
backdrop 18:64
backdrops 22:63
backe 7:76
backe* 7:81
backen 7:81
backf* 7:71
backform 7:71
backg* 5:24 12:23
background 5:27
backgroundnoise 12:67
backl* 13:69
backlight 13:69
backo* 7:66
backofen 7:66
backp* 7:25 28:55
backpack 28:78
backpulver 7:59
backs* 4:78
backstory 4:78
backu* 20:64
backup 20:64
backz* 7:74
backzeit 7:74
bags 1:65
bahn 1:41
bahnf* 1:67
bahnfahrt 1:67
bahnh* 1:32 18:22 32:32
bahnhof 1:32 18:22 32:32
bahns* 1:77
bahnsteig 1:77
bake 7:80
baked 7:64
baker* 25:39 32:34
bakery 25:39 32:34
bakin* 7:35 32:46
baking 7:35 32:46
balan* 32:75
balance 32:75
balco* 0:78
balcony 0:78
balke* 30:66
balken 30:66
balko* 0:71
balkon 0:71
ball 21:80
ballo* 32:69
balloon 32:69
banan* 32:55
bananas 32:55
bands 32:62
bank 32:79
barri* 25:67
barrierefreiheit 25:67
base 11:58
basil 0:59
bass 3:79
batte* 7:51 32:26
batter 7:71
batterien 32:62
baue 4:27 22:26 32:24
bauer 31:82
bauer* 31:76
bauern 31:76
baum 28:60
baumw* 15:62
baumwolle 15:62
beach 10:81
beach* 10:35 32:34
beaches 10:59
beachten 32:58
beads 32:62
beam 30:73
beans 26:61
beant* 18:79
beantrage 18:79
beat 2:26 3:51
beats 3:71
beche* 11:38 22:37
becher 11:38 22:37
becom* 32:54
become 32:54
bed 32:57
bedeu* 32:47
bedeuten 14:62
bedeutet 28:20 32:58
bedeutung 29:36 32:39
bedie* 25:74
bedienung 25:74
bedro* 31:82
bedroht 31:66
bedrohtes 31:77
beds 0:73
beein* 10:21 32:53
beeinflussen 32:51
beeinflusst 10:24 32:47
beend* 24:62
beende 24:62
beet 0:63
beete 0:57
befes* 11:28 15:28 32:25
befestige 15:69
befestigen 11:70
befestigt 32:59
begeg* 16:62
begegnung 16:62
begin 23:65
begin* 27:24
beginn 32:58
beginnen 4:38 27:36
beginner 27:65
beginners 29:37 31:35
beginning 6:58
behal* 2:69
behalte 2:59 20:19
behalten 2:74
beheb* 24:77
behebe 24:69
beheben 24:65
behin* 3:39 5:20 13:21
behind 3:39 5:20 13:21
beide 16:57
beide* 16:61
beiden 16:61
beize* 30:65
beizen 30:65
bekommen 16:24 23:27 32:24
bekommt 21:49
belas* 9:65
belastung 9:65
beleu* 13:66
beleuchte 13:65
beleuchten 13:62
beleuchtung 13:52 32:23
belic* 5:51 32:25
belichtung 5:51 32:25
belie* 4:40 21:22 22:20
believable 4:40 21:22 22:20
below 25:61
bend 5:24 8:24 32:28
bent 32:69
benut* 25:75
benutzerfreundlich 25:64
benutzeroberfläche 25:65
beoba* 8:65 32:18
beobachte 8:61
beobachten 8:59 32:22
berec* 19:62
berechne 19:62
berei* 26:55 27:27
bereite 26:55 27:27
berg 28:67
berga* 9:78
bergab 9:64
bergauf 9:70
berge 28:64
berge* 28:73
bergen 28:73
bergt* 28:68
bergtour 28:68
besch* 11:26 14:24 21:26
beschichtung 11:62
beschlagen 14:57
beschleunigung 21:64
beset* 17:84
besetze 17:65
besetzen 17:75
besetzung 17:75
besetzungsliste 17:64
besic* 18:70
besichtigung 18:70
bespr* 32:60
besprechen 32:60
besse* 16:64
bessere 16:64
beste* 32:79
bestehen 32:65
besteht 32:65
bestellung 32:62
besti* 23:66
bestimmt 23:66
besuc* 25:63
besucher 25:63
betra* 4:34 25:35
betrachter 25:60
betrayal 4:58
betre* 18:59
betreten 18:59
beweg* 21:61
beweggrund 4:67
beweggründe 4:62
bewegt 5:35 21:36
bewegte 5:61
bewegung 21:67
bewegungen 21:66
bewegungsablauf 21:70
bewegungsabläufe 21:64
bewegungspfad 21:64
bewegungsphasen 21:65
bewer* 17:84
bewerben 17:68
bewerber 17:69
bewerbern 17:69
bewerbung 17:80
bewerbungen 17:62
bewäs* 0:62
bewässern 0:62
bewöl* 14:62
bewölkt 14:62
bicyc* 9:48 32:33
bicycle 9:48 32:33
biene* 32:59
bienen 32:59
bigge* 0:33 8:33
bigger 0:33 8:33
bike 9:51 32:33
bild 22:78
bilda* 5:67
bildausschnitt 5:67
bilde* 5:48 6:25
bilder 5:49
bildern 5:37 6:40
bildf* 21:62
bildfolge 21:62
bildm* 22:65
bildmontage 22:65
bildr* 5:62
bildrauschen 5:62
bilds* 6:20 25:61
bildschirm 25:75
bildschirmen 25:62
bildschnitt 6:62
bildu* 25:60
bildunterschrift 25:60
bin 27:61
binde 26:64
binoc* 8:60
binoculars 8:60
bird 21:61
bis 2:21 28:22
bisho* 31:85
bishop 31:85
bisku* 7:57
biskuit 7:57
bisqu* 11:62
bisque 11:62
bitte* 26:58
bitter 26:58
black 8:53
black* 2:72
blackout 2:72
blank 2:56 32:21
blatt* 0:56
blattläuse 0:56
blech* 12:71
blechern 12:71
bleib* 30:63
bleiben 30:63
bleis* 32:65
bleistiftminen 32:65
blend* 5:41 6:28
blende 5:59 6:20
blendeffekt 6:64
blendung 13:64
blick 16:48
blind 32:62
blink* 21:63
blinking 21:63
blinz* 21:67
blinzeln 21:67
blitz 14:66
block* 16:50 19:25
blockieren 19:61
blocking 16:70
bloom 0:64
blue 25:55
blume* 0:76
blumen 0:65
blumentopf 0:70
blur 5:62
blurr* 5:83
blurred 5:64
blurrier 5:60
blurry 5:80
blätt* 0:84
blätter 0:84
blüte 0:62
blüte* 0:64
blüten 0:64
board 30:52 32:22
board* 1:41 30:21 31:21
boardgame 31:66
boarding 1:74
boards 30:66
bobbi* 15:73
bobbin 15:73
boden 11:18 21:40 30:20
bodie* 8:62
bodies 8:62
body 8:61
bohre 30:62
bohre* 30:79
bohren 30:72
bohrer 30:69
book 1:33 23:38
booke* 1:72
booked 1:72
booki* 19:68
booking 19:68
books 32:62
boots 28:84
both 5:26 17:24 31:26
bottl* 32:79
bottle 32:70
bottles 32:72
botto* 26:34
bottom 26:34
bough* 32:54
bought 32:54
bounc* 21:71
bounce 13:20 21:59
bouncing 21:77
bowl 11:82
bowls 11:76
box 32:65
boxof* 23:68
boxoffice 23:68
brake 9:58
brake* 9:75
brakes 9:75
braki* 9:65
braking 9:65
brand 11:32 20:36
brand* 10:73
brandung 10:73
brate 26:66
brate* 26:76
braten 26:76
brauchen 0:40
braun 0:38 7:36
bread 7:63 32:23
break 27:72
break* 19:52
breakfast 2:67
breaks 19:59
breat* 27:75
breath 27:75
breme* 1:66
bremen 1:66
brems* 9:82
bremse 9:76
bremsen 9:78
brenn* 5:22 11:63
brenne 11:72
brennen 11:79
brennofen 11:79
brennweite 5:73
brett 30:79
brett* 30:59 31:21
bretter 30:71
brettkante 30:64
brettspiel 31:66
brich* 15:69
bricht 15:69
bridg* 3:62
bridge 3:62
brief* 32:77
briefmarke 32:72
briefmarkensammlung 32:62
brigh* 13:71
bright 5:24 13:54
brighten 13:60
brighter 13:53
brightness 13:72
brill* 13:75
brille 13:68
brillengläsern 13:67
bring 14:38 32:32
bring* 16:28 23:19
bringe 16:59 23:21
bringen 23:63
brings 10:66
bringt 5:27 14:26 32:26
bronz* 32:59
bronze 32:59
brot 7:83
broth* 17:62
brother 17:62
brown 7:38 26:38
brumm* 12:79
brummen 12:79
brötc* 7:73
brötchen 7:73
bubbl* 11:41 32:39
bubble 11:39 32:34
bubbles 11:35 32:37
buch 2:62
buds 0:59
buffe* 19:60
buffer 19:60
bug 24:62
bugs 24:79
build 4:18 27:18 30:34
build* 18:49 32:18
building 18:77
buildings 5:35 32:36
bunch 15:63
bund 15:62
bunts* 32:60
buntstift 32:60
burni* 26:62
burning 26:62
bus 1:36 19:33
but 29:55
butte* 7:76
butter 7:76
butto* 24:21 25:59
button 24:26 25:52
buttons 25:57
buyer* 23:80
buyers 23:80
buzzi* 12:77
buzzing 12:77
bäume* 32:61
bäumen 32:61
bösew* 4:77
bösewicht 4:77
büche* 32:75
bücher 32:69
büchern 32:62
bügel* 15:58
bügeln 15:58
bühne 16:65
bündc* 15:66
bündchen 15:66
bündi* 25:62
bündig 25:62
bürge* 32:56
bürgeramt 32:56
cabin 28:75
cafe 18:55
cake 7:82
calen* 19:77
calendar 19:77
calib* 5:64
calibrate 5:64
call 17:35 19:46
callb* 17:81
callback 17:76
callbacks 17:67
calle* 32:59
called 32:59
calli* 24:58
calling 24:58
calls* 19:61
callsheet 19:61
callt* 19:78
calltime 19:78
camer* 5:48 32:36
camera 5:48 32:36
cance* 1:62
cancel 1:62
candi* 17:80
candidate 17:68
candidates 17:75
canyo* 32:55
canyon 32:55
cap 32:61
capti* 25:59
caption 25:59
captu* 31:86
capture 31:86
car 22:32 32:32
card 32:63
cardb* 13:35 32:37
cardboard 13:35 32:37
cards 32:56
carpe* 30:75
carpenter 30:65
carpentry 30:65
carri* 1:79
carriage 1:79
carto* 21:71
cartoon 21:71
carts 32:57
cast 16:27 17:49
casti* 17:59 32:27
casting 17:55 32:31
castingliste 17:70
castingrunde 17:61
castl* 31:80
castle 31:64
castling 31:76
cat 32:67
catch 1:63 2:19
catch* 3:53 26:26
catching 26:62
catchy 3:75
cause* 22:32
causes 22:32
cds 32:64
celes* 8:62
celestial 8:62
cente* 7:74
center 7:74
centr* 7:38 11:37
centre 7:38 11:37
ceram* 11:80
ceramic 11:72
ceramics 11:73
cgi 22:66
chain 9:84
chair 30:69
chalk 32:57
chanc* 14:58
chance 14:58
chang* 5:40 9:21 20:18
changes 20:55
changing 5:51 9:27
chann* 12:68
channel 12:68
chapt* 2:61
chapter 2:61
chara* 4:36 21:37
character 4:32 21:35
characters 4:40 21:35
check 18:20 31:21 32:41
check* 31:77
checkmate 31:77
cheek 13:60
chess 31:60 32:24
chess* 31:83
chessboard 31:67
chessmen 31:65
chesspiece 31:75
chick* 26:65
chicken 26:65
child 17:62
chin 13:65
choic* 32:51
choice 32:51
choos* 17:20 20:20 25:21 27:20
choose 17:20 20:20 25:21 27:20
chord 3:64
chord* 3:76
chords 3:76
choru* 3:82
chorus 3:82
cinem* 23:82
cinema 23:78
cinemas 23:75
citie* 23:61
cities 23:61
city 8:35 22:37
class 2:19 32:58
class* 2:37 24:36
classes 24:62
classroom 2:65
clay 11:84
clean 32:72
clean* 22:34 30:36
cleanly 22:34 30:36
clear 14:80
clear* 4:50 14:25
clearer 4:70
clears 14:61
click 9:25 24:48
click* 12:55
clicks 12:55
clima* 4:68
climax 4:68
climb 28:79
climb* 9:80
climbing 9:75
climbs 9:66
clip 6:58 32:26
clipp* 12:63
clipping 12:63
clips 6:85
cloak* 32:57
cloakroom 32:57
clock 32:62
close 1:21 24:40 32:20
close* 5:23 18:24 32:30
closed 18:56
closers 32:68
closeup 5:53
closi* 18:57
closing 18:57
cloth* 20:83
clothes 20:77
clothing 20:76
cloud 14:61
cloud* 14:63 22:19
clouds 14:69
cloudy 14:53 22:24
clutt* 25:68
cluttered 25:68
coach 1:63
coast 10:62 32:19
coast* 10:74
coastal 10:62
coastline 10:65
coat 20:67
coax 16:74
code 24:84
codin* 24:27 32:48
coding 24:27 32:48
coffe* 32:66
coffee 32:66
cog 9:62
coins 32:79
cold 0:26 14:24 32:27
colla* 7:42 11:39
collapse 7:74
collapses 11:57
collapsing 11:62
colle* 2:38 32:37
collectible 32:65
college 2:66
color 32:56
colou* 31:36 32:39
colour 31:61
coloured 32:62
combi* 32:75
combine 32:75
come 9:37 10:36
comes 15:66
comet 8:77
comin* 15:57
coming 15:57
commu* 1:73
commute 1:65
commuters 1:60
compa* 32:48
compare 17:36 32:34
compass 28:27 32:52
compe* 27:62
competition 27:62
compi* 24:86
compile 24:62
compiler 24:86
compl* 8:33 16:39
completely 8:56
complex 16:68
compo* 22:67
compose 3:63
composite 22:70
composited 22:71
compositing 22:86
compost 0:75
compr* 5:35 12:37
compressed 5:59
compression 12:65
conce* 2:66
concentrate 2:66
confl* 4:76
conflict 4:76
conju* 29:82
conjugate 29:77
conjugation 29:69
conne* 1:81
connecting 1:74
connection 1:76
conse* 6:70
consecutive 6:70
consi* 16:56
consistent 16:56
const* 8:72
constellation 8:65
constellations 8:59
consu* 32:60
consume 32:60
conta* 0:27 6:26 32:25
contain 6:64
container 0:66
containers 32:61
conti* 20:61 21:21
continuity 20:79
continuous 21:68
contr* 13:21 21:20 25:39
contrast 13:27 25:51
control 21:62
conve* 29:54
conversation 29:54
convi* 17:58
convincing 17:58
cook 26:85
cooki* 7:21 26:21 32:39
cookies 7:68
cooking 26:27 32:50
cools 7:57
coord* 3:25 32:45
coordinate 3:25 32:45
coppe* 32:53
copper 32:53
copy 21:58
coral 10:79
cores 32:62
corne* 5:35 30:31
corners 5:35 30:31
corre* 15:38 29:39
correct 29:67
correctly 15:66
cosmo* 8:65
cosmos 8:65
cost 32:72
costu* 20:68
costume 20:63 32:21
costumes 20:71
cotto* 15:38 32:36
cotton 15:38 32:36
count* 31:36 32:39
counterfeit 32:65
counters 31:61
cours* 2:73
coursework 2:73
court* 18:74
courtyard 18:74
cover 1:36 25:38
cover* 7:72
covered 7:72
crabs 10:64
crack 11:38 32:37
crack* 11:35 12:42
cracked 32:57
cracking 11:74
crackle 12:80
cracks 11:76
cram 2:66
cramm* 2:76
cramming 2:76
crane 32:69
crane* 32:61
cranes 32:61
crash 24:85
cream 26:62
creat* 13:36 22:36
creates 13:62
creature 22:62
credi* 2:62
credits 2:62
cremi* 26:73
cremig 26:61
cremige 26:65
crew 18:20 19:64
crock* 11:70
crockery 11:70
cross 31:66
cross* 6:65
crossfade 6:65
crowd 17:57
crowd* 25:56
crowded 25:56
crows 32:59
crumb 7:73
crust 7:84
cue 16:63
cuff 15:64
cupca* 7:65
cupcakes 7:65
cups 11:58
curl 0:37 10:37
curli* 0:61
curling 0:61
curly 22:62
curre* 10:82
current 10:77
currents 10:75
curry 26:56
curve* 15:27 21:26 32:26
curved 15:38 32:37
curves 21:62
custo* 17:37 22:39
custom 22:67
customary 17:64
cut 6:51 30:22
cutaw* 6:59
cutaway 6:59
cutou* 22:58
cutout 22:58
cuts 6:61 30:20
cutti* 15:62
cutting 15:62
cycle 21:81
cycle* 9:60
cycleway 9:60
cycli* 9:58 32:20
cycling 9:58 32:20
daily 19:36 29:36
damag* 10:68
damage 10:68
dame 31:86
damen* 31:62
damenopfer 31:62
damp 11:71
dark 13:33 28:32
darkn* 5:64
darkness 5:64
darst* 16:53 20:19
darsteller 16:52 20:24
darstellerinnen 17:64
darstellern 16:64
darstellung 16:64
date 2:39 19:34
daten* 24:62
datenstruktur 24:62
dates 19:67
dativ 29:62
dauer 6:26 19:52
dauer* 19:35 32:34
dauert 19:35 32:34
daume* 3:35 32:33
daumen 3:59
daumenkino 32:55
day 1:21 10:18 19:40
dayli* 13:26 19:26 28:26
daylight 13:26 19:26 28:26
days 19:57 32:20
dazu 16:50 26:32
deadl* 19:77
deadline 19:65
deadlines 19:71
debug 24:82
debug* 24:83
debuggen 24:69
debugger 24:58
debugging 24:80
decid* 17:35 23:35
decide 17:35 23:35
decim* 32:62
decimal 32:62
deep 0:20 10:42 32:21
defen* 31:61
defence 31:61
defin* 2:37 21:38
define 21:66
definitionen 2:63
dehnb* 15:62
dehnbarem 15:62
dekli* 29:63
deklination 29:63
delay 1:52 19:27
delay* 1:58 19:19
delayed 1:50 19:24
delays 1:62
delfi* 10:60
delfine 10:60
deliv* 16:65
delivered 32:67
delivery 16:79
demo 17:57
demob* 17:76
demoband 17:76
demon* 16:60
demonstrate 16:60
denim 15:80
dense 7:80
depar* 1:83
depart 1:71
departure 1:79
departures 1:64
depth 5:74
depth* 22:62
depthmap 22:62
derai* 9:79
derailleur 9:79
derse* 32:53
derselben 32:53
desce* 28:66
descend 28:61
descent 9:20 28:61
desig* 25:58
design 25:68
designer 20:56
despi* 7:64
despite 7:64
detac* 11:68
detach 11:68
detec* 17:51 20:24
detective 17:51 20:24
deute 4:49 14:27
deuts* 29:73
deutsch 29:63
deutschen 29:62
devel* 24:65
developer 24:65
diago* 31:71
diagonally 31:71
diale* 29:78
dialect 29:67
dialekt 29:69
dialo* 4:64
dialog 4:80
dialoge 4:41 32:39
dialogue 4:58
dicht* 14:37 32:32
dichter 14:61
dichtung 32:54
dick 11:70
dicke 14:64
dicke* 30:64
dickes 30:64
did 6:20 7:19 32:37
diese* 5:21 12:21 15:21 32:20
diesem 5:21 12:21 15:21 32:20
differ 32:62
difference 10:28 29:26 32:27
different 29:27
diffu* 13:82
diffus 13:62
diffuser 13:78
diffusor 13:64
digit* 22:69
digital 22:62
digitalen 22:67
digitally 22:68
dim 5:26 13:28 32:25
dinge* 29:64
dingen 29:64
dinke* 7:68
dinkelmehl 7:68
dinne* 26:84
dinner 26:84
direc* 16:64
direct 0:20 16:59
directing 16:70
direction 16:63
directly 7:63
director 16:68
directors 32:52
direk* 24:62
direkt 24:62
disap* 10:27 22:24 24:26
disappear 22:33 24:36
disappears 10:67
disco* 4:37 32:36
discounts 32:62
discover 4:64
discu* 32:54
discuss 32:54
dish 26:72
displ* 32:58
display 32:58
dispo* 19:74
disposition 19:74
disso* 6:72
dissolve 6:72
dista* 8:24 27:56
distance 27:72
distances 27:58
distant 5:26 8:51
distanz 27:66
disti* 4:57
distinct 4:57
disto* 12:67
distortion 12:67
distr* 23:76
distribute 23:65
distributes 19:59
distribution 23:80
distributor 23:78
distributors 23:59
docum* 23:77
documentaries 23:66
documentary 23:66
dog 32:71
doku 23:67
dokum* 23:73
dokumentarfilm 23:73
dolph* 10:64
dolphins 10:64
donat* 32:67
donate 32:51
donations 32:62
donne* 14:66
donner 14:66
door 32:73
doors 1:58
doppe* 13:60
doppelte 13:60
dots 8:56
doubl* 8:63
double 8:63
dough 7:85
dowel* 30:74
dowels 30:74
down 3:18 9:23 10:20 21:19
downh* 9:76
downhill 9:76
drach* 22:59
drache 22:59
drago* 22:62
dragon 22:62
drain* 0:75
drainage 0:75
drama 20:61
drama* 4:77
dramatic 4:65
dramatisch 4:64
dramaturgie 4:56
draw 32:62
drawi* 2:41 21:41
drawing 2:74
drawings 21:75
drawn 21:62
dreh 19:32 22:38
dreha* 19:62
dreharbeiten 19:62
drehb* 4:48 32:26
drehbeginn 19:73
drehbleistift 32:60
drehbuch 4:53 32:30
drehbuchs 4:58
drehbuchseite 4:62
drehe* 18:59
drehen 18:59
drehg* 18:85
drehgenehmigung 18:84
drehgenehmigungen 18:62
drehk* 18:66
drehkulisse 18:66
dreho* 18:73
drehort 18:68
drehorte 18:71
drehortsuche 18:63
drehp* 19:45 32:26
drehplan 19:53 32:30
drehplatz 18:73
drehs* 11:35 19:38
drehscheibe 11:59
drehschluss 19:65
dreht 32:62
dreht* 19:64
drehtag 19:63
drehtage 19:69
drehtagen 20:60
drehtags 19:62
drehv* 19:62
drehvorbereitung 19:62
drehw* 19:62
drehwoche 19:62
drehz* 19:74
drehzeit 19:74
drei 2:21 17:20 19:18 20:19
dreiv* 3:62
dreivierteltakt 3:62
dress 20:52 32:25
dress* 20:67
dressing 20:67
dried 11:67
dries 11:76
drift 6:34 32:38
drill 30:80
drill* 29:57
drills 29:57
drive* 18:66
driveway 18:66
drivi* 30:63
driving 30:63
drizz* 14:65
drizzle 14:65
droop 0:61
droop* 0:75
drooping 0:75
drop 14:36 27:37
drops 14:66
druck* 32:69
drucken 32:69
drum 3:60
drums 3:75
dry 11:55 14:25
dryin* 11:81
drying 11:81
dröhn* 12:55
dröhnen 12:55
drück* 25:63
drücken 25:63
duft 32:60
dumpf 12:60
dumpf* 12:71
dumpfe 12:59
dumpfen 12:61
dunes 10:61
dunke* 5:20 13:40 28:20
dunkel 5:26 13:51
dunkelheit 28:62
dunkl* 13:34 25:39
dunklem 25:67
dunklen 13:57
dupli* 20:63
duplicates 20:63
durat* 19:67
duration 19:67
durch 27:36 31:25
durch* 27:32 32:18
durchgebacken 7:65
durchgehen 2:63
durchhalten 27:72
durchmesser 32:65
durin* 2:28 16:29
during 2:28 16:29
dusch* 32:65
duschkopf 32:65
dämpf* 12:62
dämpfe 12:62
dübel 30:79
dünen 10:63
dünge* 0:80
düngen 0:65
dünger 0:77
dünn 26:67
dünne 26:64
dünne* 32:66
dünner 32:66
dünst* 26:67
dünsten 26:67
dürfe* 0:19 18:59
dürfen 0:19 18:59
ear 3:60
earli* 19:57
earlier 19:57
early 0:24 1:25 4:28
earne* 4:56
earned 4:56
earth 8:72
earth* 11:62
earthenware 11:62
ease 21:65
easie* 25:72
easier 25:72
easil* 29:66
easily 29:66
easin* 21:62
easing 21:62
easy 3:25 25:52
eatin* 0:63
eating 0:63
ebbe 10:83
ebene* 30:58
ebenem 30:58
echo 12:68
ecken 32:62
edge 15:28 30:40
edges 5:22 15:25 32:26
edit 32:51
editi* 6:72
editing 6:72
edito* 6:73
editor 6:73
effec* 22:80
effects 22:80
effek* 22:81
effekt 22:59
effekte 22:74
effekten 22:72
effiz* 2:58
effizient 2:58
eggs 7:61
eiche 30:62
eier 7:59
eiert 9:64
eigen* 12:37 18:37
eigenen 12:64
eigentümers 18:65
eignen 0:26 18:27 27:27
einan* 16:64
einander 16:64
einba* 27:62
einbauen 27:62
einfa* 7:20 18:19 25:21 32:20
einfach 7:37 18:35
einfache 25:65
einfacher 32:62
einfl* 32:56
einfluss 32:56
einfü* 22:59
einfügen 22:59
einga* 24:38 32:36
eingabe 24:66
eingang 32:62
einge* 7:34 22:31
""",
"""
eingefallen 7:67
eingefärbt 32:62
eingefügte 22:69
eingesunken 7:65
eingä* 3:83
eingängig 3:70
eingängige 3:62
eingängiger 3:71
einho* 18:65
einholen 18:65
einla* 17:78
einladen 17:68
einladung 17:71
einma* 24:58
einmal 24:58
einnä* 15:76
einnähen 15:76
einpa* 14:67
einpacken 14:67
einpl* 19:65
einplanen 19:65
einpr* 2:77
einprägen 2:77
einre* 23:79
einreichfrist 23:65
einreichung 23:71
einsa* 3:35 16:36
einsatz 3:35 16:36
einse* 13:67
einseitig 13:67
einst* 6:58 19:20
einstellung 19:62
einstellungen 6:74
einte* 27:65
einteilen 27:65
einto* 26:66
eintopf 26:66
eintr* 24:51 32:26
eintrag 24:72
eintrittskarten 32:62
einza* 29:65
einzahl 29:65
einze* 6:25 21:51
einzelbilder 6:25 21:51
elast* 15:53 32:25
elastisch 15:38 32:35
elastischen 15:65
elect* 32:53
election 32:53
eleme* 24:75
element 24:75
eleva* 28:38 32:36
elevation 28:65
elevator 32:61
emoti* 16:82
emotion 16:75
emotional 16:66
emotionen 16:62
empfa* 20:59
empfang 20:59
empty 18:75
encou* 16:62
encourage 16:62
end 8:58
ende 4:42 6:32
endet 23:65
endga* 31:73
endgame 31:73
endin* 4:48 29:24
ending 4:56
endings 29:67
endli* 27:64
endlich 27:64
endlo* 24:62
endlosschleife 24:62
ends 15:62
endsp* 27:38 31:37
endspiel 31:65
endspurt 27:65
endun* 29:74
endung 29:74
endur* 27:82
endurance 27:82
energ* 27:74
energie 27:65
energy 27:63
eng 25:63
engen 13:55
enger 15:62
enger* 17:64
engere 17:64
engli* 29:74
englisch 29:62 32:19
englische 29:62
english 29:77
enoug* 2:26 14:25 23:28
enough 2:26 14:25 23:28
ensem* 16:83
ensemble 16:83
enter* 16:59
entering 16:59
entfe* 6:20 22:31
entferne 22:48
entfernen 6:41 22:28
entfernt 32:74
entfernung 8:73
enthü* 4:63
enthüllung 4:63
entka* 32:62
entkalke 32:62
entra* 16:76
entrance 16:76
entst* 32:57
entstehen 10:19 32:49
entsteht 32:65
entwe* 1:21 20:20 25:20 32:22
entwerfe 20:37 25:36
entwertet 32:67
entwertung 1:64
entwi* 4:51 24:27
entwickler 24:65
entwicklung 4:71
entwu* 32:55
entwurf 32:55
envel* 32:73
envelope 32:62
envelopes 32:62
epoch* 20:61
epoche 20:61
equal* 12:52 17:24
equalizer 12:74
equally 17:58
equip* 19:56
equipment 19:56
erase 22:65
erase* 32:65
eraser 32:65
erbt 32:62
erde 0:46 8:37
erfan* 15:20 32:50
erfand 15:20 32:50
erinn* 2:66
erinnern 2:66
erken* 8:35 14:18
erkenne 8:39
erkennt 14:63
erklä* 4:25 16:28 32:26
erklären 16:40 32:37
erklärungen 4:60
erlau* 18:82
erlaubnis 18:75
erlaubt 18:75
ernte* 0:64
ernten 0:64
errei* 1:32 23:33
erreiche 1:20 23:42 28:20
erreichen 1:40 8:20 23:21
error 24:66
error* 24:72
errors 24:72
ersch* 8:53 19:25
erscheinen 19:59
erscheint 8:74
erset* 9:27 22:50
ersetzen 22:70
ersetzt 9:67
erst 4:61
ersta* 23:65
erstaufführung 23:65
erste 21:57
erste* 17:29 22:30
erstelle 17:29 22:30
ertei* 18:61
erteilt 18:61
erzäh* 4:81
erzähle 4:60
erzählen 4:71
erzähler 4:64
erzählung 4:63
eröff* 31:74
eröffnung 31:74
escap* 8:61
escape 8:61
essen 26:73
estim* 28:56
estimate 28:56
etwas 24:66
even 27:70
eveni* 2:36 14:33
evening 2:36 14:33
evenl* 13:75
evenly 13:75
ever 8:61
every* 2:20 17:21 19:20 24:19
everyone 17:37 19:36
everything 2:36 24:34
exact* 3:63
exactly 3:63
exam 2:82
exams 2:79
excep* 24:65
exception 24:65
excha* 32:54
exchange 32:54
exerc* 3:60
exercises 3:60
exit 4:35 24:34
expan* 29:61
expand 29:61
expla* 32:59
explain 32:59
explo* 22:85
explosion 22:85
expor* 6:50 21:26
exportiere 6:50 21:26
expos 4:53
expos* 5:64
exposed 10:53
exposure 5:78
expre* 1:48 16:36
express 1:81
expression 16:73
expressions 16:63
exten* 32:62
extend 32:62
exter* 18:77
exterior 18:77
extra 19:75
extra* 17:56 19:19
extras 17:56 19:19
eye 21:38 25:35
eyes 5:40 13:40
fabri* 15:56 18:30
fabric 15:82
fabrik 18:76
fabrikhalle 18:67
face 13:81
faces 5:64
facia* 16:73
facial 16:73
facto* 18:79
factory 18:79
facts 2:76
fade 6:65
faded 28:59
faden 15:83
fahre* 32:56
fahren 32:56
fahrg* 1:64
fahrgast 1:64
fahrk* 1:79
fahrkarte 1:72
fahrkarten 1:67
fahrp* 1:65
fahrplan 1:65
fahrr* 9:69
fahrrad 9:61 32:24
fahrradbremsen 9:60
fahrradhelm 9:62
fahrradkette 9:65
fahrradreifen 9:56
fahrs* 1:64
fahrschein 1:64
faint 12:63
fairl* 17:59
fairly 17:59
fake 22:71
fall 29:63
falle* 0:53 7:26
fallen 0:53 7:26
falli* 0:39 32:35
falling 0:39 32:35
falls 10:63
falls* 32:63
fallschirm 32:63
falsc* 3:25 5:26 32:24
falsche 3:35 5:37
falschen 32:58
famil* 32:69
familiennamen 32:55
families 32:62
far 1:19 10:20 12:19 23:21
farbe 25:66
farbe* 25:57 32:21
farben 25:57 32:21
farbp* 25:75
farbpalette 25:75
farbt* 13:70
farbtemperatur 13:70
fare 1:71
farth* 10:72
farther 10:72
fashi* 20:64
fashion 20:64
fassu* 23:64
fassung 23:64
fast 5:50 27:22
faste* 3:19 15:20 27:21 32:20
fastener 15:64
faster 3:25 27:27 32:25
faule* 0:60
faulen 0:60
feath* 32:59
feather 32:59
feder* 21:61
federnden 21:61
feedb* 16:63
feedback 16:63
feel 16:24
feels 21:59
feet 21:62
fehle* 24:76
fehlen 0:65
fehler 24:85
fehlt 1:74
feine 15:63
feins* 6:65
feinschnitt 6:65
feld 31:81
felde* 31:76
felder 31:76
felge 9:65
felsi* 28:60
felsige 28:60
femin* 29:61
feminine 29:61
fenst* 0:24 32:23
fenster 0:32
fensterkitt 32:65
fensterplatz 1:65
ferie* 32:61
ferienprogramm 32:61
fern 0:65
fernh* 0:63
fernhalten 0:63
fernv* 1:57
fernverkehr 1:57
ferti* 0:18 23:65
fertige 23:64
fertigen 23:72
fertiger 23:61
fertilizer 0:68
fest 9:37 20:33
feste* 32:58
festen 32:58
festi* 23:80
festival 23:88
festivalplakat 25:59
festivals 23:76
festl* 20:59
festlichen 20:59
fetch 32:63
feuch* 0:32 7:34
feucht 0:20 7:41 11:21
feuchtigkeit 0:60
feuer 22:58
few 6:36 15:38
figur 20:27 21:32
figur* 4:28 31:40
figure 21:62
figuren 4:33 31:47
fill 13:76
filme 5:33 23:40
filme* 18:56
filmen 18:56
filmg* 20:48
filmgarderobe 20:48
filmm* 23:66
filmmarkt 23:66
filmr* 23:69
filmrechte 23:69
films 4:53
films* 6:40 13:21 23:21
filmschnitt 6:61
filmsequenz 6:64
filmstart 23:66
filmstudio 13:65
filmt* 18:74
filmteam 18:74
filmv* 23:84
filmverleih 23:73
filmvertrieb 23:81
final* 2:41 4:22
finale 4:76
finalisiert 19:62
finalists 17:54
finals 2:77
find 17:43 24:18
finde* 17:26 18:26 25:27
finden 17:26 18:26 25:27
finge* 3:73
finger 3:69
fingers 3:58
finis* 27:49
finish 19:20 27:61
finished 23:66
firin* 11:83
firing 11:83
firings 11:57
fisch* 10:67
fische 10:67
fish 10:40 32:37
fit 3:22 19:43
fits 9:24 15:28 32:29
fitte* 32:58
fitted 32:58
fitti* 20:73
fitting 20:73
fix 9:26 26:26 30:28
flach 10:36 22:35
flaky 7:55
flasc* 32:62
flaschenzug 32:62
flash* 2:46 4:38
flashback 4:76
flashbacks 4:68
flashcards 2:79
flask 32:56
flat 9:42
fleck* 0:63
flecken 0:63
flick* 9:38 13:33
flicken 9:65
flickering 13:55
float 21:37 32:30
float* 22:62
floating 22:62
flood* 10:59
floods 10:59
floor 16:24 28:28 30:25
flour 7:54 26:26
flowe* 0:74
flower 0:59
flowers 0:68
fluen* 29:71
fluency 29:57
fluent 29:63
fluff* 7:67
fluffy 7:67
flur 32:59
flut 10:75
fläch* 32:72
flächen 32:72
flüss* 21:79
flüssig 21:60
flüssige 21:66
flüssiger 21:65
foam 10:59
focal 5:53
focus 5:79
fog 14:48 32:18
fokus 5:67
fokus* 5:62
fokussieren 5:62
fold 32:72
folia* 0:65
foliage 0:65
follo* 28:29
follow 3:18
follows 28:66
font 25:83
fonts 25:73
fool 32:62
foota* 6:38 22:23
footage 6:38 22:23
foots* 12:57
footsteps 12:57
footw* 20:64
footwear 20:64
force 31:75
force* 16:66
forced 16:66
forec* 14:73
forecast 14:73
foreg* 5:64
foreground 5:64
fores* 4:38 28:36
foreshadow 4:66
forest 28:62
forev* 31:61
forever 31:61
forge* 2:78
forgetting 2:78
fork 31:40 32:34
form 8:20 14:38 32:21
forma* 4:60 20:21
formal 20:61
format 4:71
formatiere 4:62
forme 11:67
forme* 11:74
formen 11:74
formi* 14:61
forming 14:61
forms 29:68
formu* 2:67
formulas 2:67
forst* 28:61
forstweg 28:61
forts* 27:64
fortschritte 27:64
foto 5:72
fotog* 5:38 32:32
fotografiere 32:54
fotografieren 5:62
fotos 5:62
fount* 32:62
fountain 32:62
four 32:56
frame 9:33 22:34
frame* 6:30 21:49
frames 6:30 21:49
frami* 5:65
framing 5:65
franz* 29:79
französisch 29:63
französische 29:63
französischen 29:67
frayi* 15:77
fraying 15:77
freez* 5:26 24:41
freeze 5:38 24:39
freezer 32:61
freezes 24:60
freib* 31:64
freibauern 31:64
freis* 22:76
freistellen 22:68
freistellung 22:62
freit* 2:24 14:26 19:25
freitag 2:24 14:26 19:25
fremd* 29:63
fremdsprache 29:63
frenc* 29:64 32:18
french 29:64 32:18
frequ* 12:77
frequency 12:66
frequenz 12:67
fresh 26:70
fress* 0:63
fressen 0:63
fridg* 7:68
fridge 7:68
fring* 22:70
fringe 22:70
frisc* 32:54
frischer 32:54
frist* 19:62
fristen 19:62
front 5:25 9:26 14:24
frost 0:19 14:60
frost* 0:62
frostproof 0:62
fry 26:80
früh 14:37 19:36
frühe* 32:67
früher 32:67
frühs* 1:62
frühstücken 1:62
full 5:68
funct* 24:67
function 24:67
funke 32:63
funke* 8:58 22:20
funkeln 8:72
funkelt 8:58
funken 22:59
funkt* 24:37 32:25
funktion 24:73
funktioniert 32:48
furni* 30:69
furniture 30:69
fußgä* 18:63
fußgängerzone 18:63
fäden 15:65
fährt 1:79
fällt 7:53 11:25
fässe* 32:65
fässer 32:65
führe 16:65
führt 16:20 20:21 28:41
führu* 13:62
führungslicht 13:62
füllu* 7:60
füllung 7:60
fünf 27:73
fürs 4:61
füße 21:70
gabel 31:78
gain 12:59
galax* 8:82
galaxie 8:73
galaxy 8:79
gambi* 31:72
gambit 31:72
gang 9:28 21:53
ganga* 21:66
gangart 21:66
ganz 13:26 29:24 30:25
ganze 19:34 31:39
ganze* 2:57
ganzen 2:57
gap 6:79
garde* 0:27 20:27 32:32
garden 0:55 32:28
gardening 0:25 32:51
garderobe 20:59 32:23
garli* 26:81
garlic 26:81
garme* 20:76
garment 20:66
garments 20:65
garn 15:83
garte* 0:53 32:30
garten 0:55 32:25
gartenarbeit 32:61
gartenerde 0:62
gate 32:58
gear 9:64
gears 9:81
gebe 16:23 26:20 32:39
gebet* 32:58
gebeten 32:58
gebra* 11:39 20:34
gebrannten 11:68
gebraucht 20:57
gebur* 32:62
geburtsurkunde 32:62
gebäc* 7:72
gebäck 7:72
gebäu* 18:78
gebäude 18:78
gedrä* 25:62
gedrängt 25:62
gedäc* 2:78
gedächtnis 2:78
geeig* 15:27 18:50
geeignet 15:38 18:37
geeigneten 18:57
gefor* 11:70
geformten 11:70
gefun* 32:60
gefundenen 32:60
gefäß 11:65
gefüh* 16:55
gefühl 16:55
gegen 13:21 31:23 32:21
gegen* 5:29 13:49
gegenlicht 5:29 13:49
gegne* 31:84
gegner 31:83
gegnerischen 31:64
gehen 7:27 21:27 32:24
gehören 17:38 25:38
gehört 17:21 19:20
gelb 0:65
gelds* 32:62
geldscheine 32:62
gelen* 21:74
gelenke 21:64
gelenken 21:64
gelän* 18:84
gelände 18:84
gemei* 32:72
gemeinsam 32:72
gemüs* 0:41 26:41
gemüse 0:53 26:28
gemüsepfanne 26:59
genau 24:58
gende* 29:61
gender 29:61
geneh* 18:82
genehmigung 18:82
geome* 22:73
geometrie 22:62
geometry 22:62
gepre* 32:62
gepresst 32:62
geprä* 32:62
geprägt 32:62
gepäc* 1:37 28:36
gepäck 1:37 28:36
gerad* 30:54 32:23
gerade 30:54 32:23
gerat* 26:67
geraten 26:67
geric* 26:59
gericht 26:59
germa* 29:77
german 29:77
geruc* 32:61
geruch 32:61
gerät* 18:59
gerätewagen 18:59
geräu* 12:59
geräusche 12:59
gesan* 3:64
gesang 3:64
gesch* 4:33
geschichte 4:73
geschlagen 31:66
geschlecht 29:63
geschwindigkeit 21:58
gesic* 13:73
gesicht 13:71
gesichtshälfte 13:57
gesta* 25:79
gestalte 25:60
gestalten 25:76
geste* 16:57
gesten 16:57
gesti* 16:79
gestik 16:77
gestikulieren 16:60
gestu* 16:79
gesture 16:76
gestures 16:63
gesuc* 17:64
gesucht 17:64
getra* 20:61
getragen 20:61
gets 15:37 23:35
getti* 14:36 27:36
getting 14:36 27:36
gewic* 21:67
gewicht 21:67
gewin* 31:74
gewinne 31:74
gewit* 14:79
gewitter 14:79
gewün* 16:62
gewünschten 16:62
gezei* 10:35 21:42
gezeichnet 21:60
gezeichnete 21:78
gezeichneten 21:57
gezeiten 10:66 32:19
geöff* 32:72
geöffnet 32:72
gibt 14:20 16:23 23:20 32:19
gieße* 0:71
gießen 0:71
gift 32:63
gilt 1:38 32:36
gipfe* 28:71
gipfel 28:71
gitar* 3:75
gitarre 3:72
gitarrensolo 3:59
give 4:57
glanc* 25:65
glance 25:65
glanz 13:50 30:25
glanz* 13:68
glanzstellen 13:68
glare 13:79
glas 32:75
glasb* 32:56
glasbläserei 32:56
glasf* 32:62
glasflasche 32:62
glasi* 11:74
glasiere 11:62
glasieren 11:65
glasp* 32:66
glasprisma 32:66
glass 22:25 32:53
glass* 13:58 32:19
glasscheiben 32:57
glasses 13:75
glasu* 11:83
glasur 11:83
glatt 30:68
glaub* 16:36 22:24
glaubhaft 16:63
glaubwürdig 4:27 21:25 22:26
glaubwürdige 16:38 22:36
glaubwürdiger 16:61
glaze 11:82
glaze* 11:72
glazed 11:72
glazi* 11:62
glazing 11:62
gleich 29:65
gleiche 26:66
gleichmäßig 7:36 13:37
gleichmäßiger 13:55
gleichmäßiges 3:35 13:34
gleichzeitig 3:25 16:27 32:23
gleis 1:80
globe 32:54
gloom* 3:72
gloomy 3:72
gloss* 7:70
glossy 7:70
glove* 9:57
gloves 9:57
glow 8:50 13:25
glue 30:78
glänz* 13:36 32:34
glänzt 13:36 32:34
glühw* 32:56
glühwürmchen 32:56
goal 4:63
goes 7:66
grafi* 25:53
grafikdesign 25:53
grain 5:26 30:47
grain* 5:73
grainy 5:73
gramm* 29:71
grammar 29:64
grammatical 29:64
grammatik 29:69
grant 18:62
graph* 25:36 32:38
graphic 25:61
graphite 32:65
grass 14:66
grat 28:62
graue* 14:36 25:36
grauen 14:62
grauer 25:61
grave* 27:63
gravel 27:63
gravi* 8:63
gravity 8:63
gravy 26:61
greas* 9:74
grease 9:74
green 22:65
green* 22:86
greenscreen 22:86
grenz* 1:57
grenze 1:57
grid 25:72
grit 30:55
groun* 21:62
ground 21:62
group 19:32 32:39
grow 0:78
groß 8:78
große 23:61
grund 25:67
grund* 32:55
grundstück 32:55
größe 32:64
grün 10:27 22:25 32:26
grüne* 22:56
grüner 22:56
guess* 4:54
guesses 4:54
guest* 32:60
guests 32:60
guida* 16:69
guidance 16:69
guide 16:52 25:25
guine* 32:62
guinea 32:62
guita* 3:80
guitar 3:80
gum 32:54
gummi 32:62
gummi* 32:67
gummiball 32:67
gummy 7:52
gurke* 0:63
gurken 0:63
haare 22:58
hafen 18:68
hagel 14:76
hail 14:63
hair 22:58 32:20
halbm* 27:67
halbmarathon 27:67
half 13:60
halfw* 6:62
halfway 6:62
hall 12:71
halle 18:74
halos 22:58
haltb* 32:60
haltbarer 32:60
halte 3:19 27:60
halte* 22:50 30:25
halten 30:60
halterung 22:71
haltu* 16:71
haltung 16:71
hamme* 30:75
hammer 30:75
hand 3:27
handg* 11:62
handgemacht 11:62
handh* 5:67
handheld 5:67
handl* 9:22 11:36
handle 11:81
handlebars 9:79
handles 11:26 23:55
handlung 4:71
handm* 11:74
handmade 11:74
hands 3:35 16:37
handy 25:62 32:19
handy* 17:73
handyvideo 17:73
happe* 19:36 32:34
happens 19:36 32:34
hard 7:37 25:33
harmo* 3:67
harmonien 3:69
harmonieren 17:56
harmonize 3:62
harmony 3:73
harne* 22:55
harness 22:55
harsh 13:70
harte 13:64
harth* 30:61
hartholz 30:61
harve* 0:58
harvest 0:58
hats 20:58
haupt* 4:18 17:44
hauptbahnhof 1:61
hauptdarsteller 17:64
hauptfigur 4:48 20:32
hauptrolle 17:72
haus 32:66
hausa* 2:59
hausaufgaben 2:59
hause 11:68
haut 13:64
head 2:60
headi* 25:59
heading 25:59
headl* 25:73
headline 25:73
headp* 12:82
headphones 12:82
heads* 17:81
headshot 17:81
healt* 0:63
healthy 0:63
hear 12:82
heari* 12:63
hearing 12:63
heat 26:38 32:35
heavi* 21:75
heavier 21:75
heavy 14:52 32:28
hefe 7:83
hefet* 7:56
hefeteig 7:56
heil 11:62
held 4:79
helde* 4:60
helden 4:60
helfe* 2:66
helfen 2:66
heliu* 32:60
helium 32:60
hell 13:62
helle 26:64
helle* 13:62
heller 13:62
helli* 13:62
helligkeit 13:62
helme* 9:39 32:36
helmet 9:39 32:36
helps 29:65
hem 15:84
hemd 20:57 32:21
hemde* 32:62
hemden 32:62
henke* 11:82
henkel 11:82
her 13:65
herau* 6:20 16:19 23:21 30:20
heraus 16:34 30:37
herausbringen 23:66
herausschneiden 6:60
herbs 0:64 26:19
herd 26:68
here 29:74
herge* 32:73
hergestellt 32:73
hero 4:60 20:20
herre* 32:55
herrenloses 32:55
herun* 0:68
herunter 0:68
heute 14:48 32:29
hidde* 15:67
hidden 15:67
hide 6:19 8:19 22:21 32:21
hier 18:36 29:38
hiera* 25:59
hierarchy 25:59
high 9:24 10:52
highl* 13:75
highlights 13:75
hike 28:80
hikin* 28:85
hiking 28:85
hills 27:51
himme* 8:57 22:28
himmel 8:49 22:36
himmelskörper 8:72
hinge* 32:62
hinges 32:62
hinte* 5:22 9:27
hinten 9:72
hintergrund 5:43 13:21
hintergrundaustausch 22:63
hintergrundgeräusche 12:65
hintergrundton 12:59
hinterrad 9:76
his 4:74
hiss 12:81
histo* 20:80
historical 20:63
historically 20:59
historienfilm 20:61
historisch 20:61
historische 20:60
hitze 26:68
hobbi* 32:55
hobbies 32:55
hobel 30:62
hoch 9:27 10:25 32:25
hochb* 0:75
hochbeet 0:75
hochw* 10:63
hochwasser 10:63
hochz* 11:22 20:53
hochzeitsszene 20:75
hochziehen 11:52
hof 18:60
hold 17:61
hole 8:33 30:37
holes 0:63
holz 30:72
holzb* 30:76
holzbrett 30:62
holzbretter 30:70
holzo* 30:62
holzoberfläche 30:62
holzp* 30:66
holzplatte 30:66
holzw* 32:56
holzweg 32:56
home 14:33 30:38
homep* 25:79
homepage 25:79
homew* 2:74
homework 2:74
hook 3:62
horiz* 8:55
horizon 8:55
horte* 0:62
hortensien 0:62
hose 15:52 20:26
hosen* 15:48
hosenbein 15:48
hot 26:62
hotel 32:74
hour 19:68
hours 19:74
house* 0:65
houseplant 0:65
hum 3:41 12:38
humid* 14:63
humidity 14:63
hund 21:27 32:48
hunde 32:61
hunde* 8:27 27:26 32:23
hundert 27:64
hundertfacher 8:65
hundesitter 32:55
hut 20:36 28:36
hydra* 32:61
hydraulischer 32:61
hält 1:21 8:19 15:21 32:21
hände 3:35 16:37
hänge* 0:82
hängen 0:82
hängt 24:39 32:37
häute* 32:59
häuten 32:59
höchs* 10:62
höchsten 10:62
höhen* 28:75
höhenmeter 28:75
höhle* 32:63
höhlen 32:63
höre 12:58
hören 12:76
hört 14:62
hüpfe* 21:74
hüpfen 21:74
hütte 28:79
hütte* 28:53
hüttenbesuch 28:53
icons 25:65
ident* 20:76
identical 20:71
identisch 20:59
identische 20:54
ihn 16:60
ihrer 20:55
illum* 13:70
illuminate 13:61
illumination 13:58
illus* 32:62
illusions 32:62
immed* 24:58
immediately 24:58
impro* 16:30 27:25
improve 27:45
improves 25:65
improvisation 16:78
improvise 16:54
inbet* 21:60
inbetweens 21:60
incli* 27:56
incline 27:56
inclu* 17:28 20:27 22:25
include 17:28 20:27 22:25
indep* 3:19 23:60
independence 3:60
independent 23:77
index 24:75
indie 23:59
indoo* 5:59
indoors 5:59
inein* 6:58
ineinander 6:58
infor* 2:66
information 2:66
ingre* 26:73
ingredients 26:73
ink 32:62
innen 7:62
innen* 18:73
innenhof 18:59
innenraum 18:67
inner* 24:59
inneren 24:59
input 24:67
ins 23:40
insel 10:54
inser* 22:62
insert 22:62
insid* 7:22 18:42 32:21
inside 7:22 18:42 32:21
inspe* 18:78
inspect 18:69
inspection 18:66
instr* 3:61
instruments 3:61
insze* 16:84
inszeniere 16:62
inszenieren 16:68
inszenierung 16:77
interchange 1:65
intercity 1:65
interessenten 17:57
interface 25:63 32:19
interior 18:64
international 23:66
internationales 23:60
interpolation 21:75
interval 27:79
intervall 27:69
interview 12:36
intro 6:56
intro* 4:54
introduce 4:54
invit* 17:54
invite 17:54
invoi* 32:60
invoice 32:60
inwar* 0:61
inward 0:61
iron 32:56
ironi* 15:62
ironing 15:62
irreg* 29:80
irregular 29:80
islan* 10:60
islands 10:60
issue* 18:71
issues 18:71
itali* 29:61
italian 29:61
item 24:59
items 24:63
itera* 24:59
iteration 24:59
its 24:25 32:49
itsel* 32:58
itself 32:58
jacke 20:50 32:31
jacke* 20:51 32:22
jacket 20:46 32:25
jackets 20:66
jahr 2:61
jahre* 2:32 32:36
jahresringe 32:61
jahreszahlen 2:53
jam 15:63
jeans 15:72
jede 4:60
jedem 9:65
jeder 4:21 6:20 12:21 27:19
jedes 5:35 12:36
jelly* 10:66
jellyfish 10:66
jena 1:58
jerse* 15:67
jersey 15:67
jewel* 20:62
jewelry 20:62
jog 27:76
jogge* 27:80
joggen 27:80
joggi* 27:66
jogging 27:66
join 6:19 30:60
joint* 21:54 30:27
joints 21:54 30:27
journ* 1:37 4:37
journey 1:37 4:37
judge 28:66
jump 6:63 31:18
jumpc* 6:63
jumpcut 6:63
jungp* 0:68
jungpflanzen 0:68
jupit* 8:76
jupiter 8:76
jury 32:62
kabel 22:74
kaffe* 32:69
kaffee 32:55
kaffeemaschine 32:62
kalen* 19:68
kalender 19:68
kalk 32:65
kalt 7:40 14:33
kalte* 32:59
kalten 32:59
kamer* 5:42 16:21
kamera 5:36 16:28
kameraaufnahmen 5:61
kamerafahrt 5:67
kameratracking 22:62
kamin 32:57
kanal 12:62
kanal* 32:59
kanaldeckel 32:59
kandi* 17:61
kandidaten 17:61
kanns* 32:70
kannst 32:70
kante 13:20 15:18 30:40
karte 28:76
karte* 2:79
karteikarten 2:79
katze 21:61
katze* 32:71
katzen 32:58
katzenauge 32:62
kaufe 1:59
kaufe* 1:62
kaufen 1:62
kaugu* 32:56
kaugummi 32:56
kaum 7:29 8:26 12:26
keeps 32:24
keime* 0:72
keimen 0:72
keine 27:60
kekse 7:65
kelp 10:62
keram* 11:86
keramik 11:84
keramikofen 11:68
keramikschale 11:58
keramiktasse 11:62
kette 9:87
kette* 9:66
kettenöl 9:66
key 3:27 13:24 22:26
keybo* 3:58
keyboard 3:58
keyfr* 21:84
keyframe 21:63
keyframes 21:83
keyframing 21:64
keyin* 22:78
keying 22:78
kiel 1:56
kiln 11:84
kilom* 27:83
kilometer 27:83
kilometre 27:54
kind 30:63
kinde* 17:60
kinderrollen 17:60
king 31:84
kino 23:82
kinos 23:73
kinos* 23:85
kinosaal 23:76
kinostart 23:81
klang 12:59
klang* 3:64
klangfolge 3:64
klapp* 9:65
klappert 9:65
klart 14:61
klass* 24:62
klassen 24:62
klaus* 2:81
klausur 2:77
klausuren 2:75
klavi* 3:51 32:32
klavier 3:51 32:32
klebe* 32:77
kleben 32:57
kleber 32:67
kleberolle 32:61
klebt 7:51 32:23
kleid 20:59 32:22
kleid* 20:82
kleider 20:72
kleidung 20:81
klein* 3:28 25:28
kleine 3:62
kleinem 25:65
kleinen 3:26 8:28 25:27
kleiner 32:62
klett* 32:56
klettverschluss 32:56
kling* 12:36 29:36
klingen 29:65
klingt 12:42 29:27
klümp* 26:61
klümpchen 26:61
knack* 9:62 12:21
knacken 9:53 12:27
knackt 9:65
knead 7:75
knees 9:62
knete 7:56
knete* 7:79
kneten 7:79
knigh* 31:85
knight 31:84
knights 31:62
knirs* 9:60
knirscht 9:60
knist* 12:50 32:27
knistern 12:55
knistert 12:37 32:38
knobl* 26:81
knoblauch 26:81
knopf 15:76
knosp* 0:62
knospen 0:62
knusp* 7:65
knusprig 7:65
knöpf* 32:62
knöpfe 32:62
koche 26:74
koche* 26:76
kochen 26:76
kochz* 26:59
kochzeit 26:59
koffe* 1:62
koffer 1:62
kombi* 22:56 32:25
kombiniere 22:56 32:25
komet 8:65
komme 1:38 32:36
komme* 10:37 26:40
kommen 10:37 26:40
kommt 23:18 32:37
kompa* 17:48
kompakt 7:58
komparsen 17:76
kompass 28:67
kompi* 24:69
kompiliert 24:69
kompo* 0:21 3:60
komponiere 3:63
komponieren 3:63
komponist 3:64
kompost 0:67
kondi* 27:74
kondition 27:74
konfl* 4:81
konflikt 4:81
konju* 29:82
konjugieren 29:66
konjunktiv 29:78
konto* 32:58
kontos 32:58
kontr* 13:36 32:36
kontrast 13:62
kontrolliert 32:62
konze* 2:76
konzentration 2:76
koord* 23:66
koordiniert 23:66
kopf 2:51 3:28
kopfh* 12:77
kopfhörer 12:74
kopfhörern 12:59
koral* 10:80
korallen 10:80
koste* 32:64
kostet 32:64
kostü* 20:65 32:20
kostüm 20:49 32:29
kostümbild 20:67
kostüme 20:68
kostümfundus 20:48
kostümprobe 20:68
kostüms 32:55
kostümwechsel 20:60
krabb* 10:66
krabben 10:66
kraft 27:65
kratz* 30:69
kratzer 30:69
krebs* 10:65
krebse 10:65
kreid* 32:62
kreidestücke 32:62
kreis* 8:28 32:52
kreisel 32:62
kreisen 8:70
kreises 32:65
krieg* 2:19 6:21 13:20 30:21
kriege 2:19 6:21 13:20 30:21
krone 32:62
krume 7:68
krust* 7:76
kruste 7:76
kräft* 27:53
kräfte 27:53
kräut* 0:55 32:23
kräuter 0:55 32:23
kuche* 7:82
kuchen 7:82
kulis* 18:64
kulisse 18:64
kunst* 13:59
kunstlicht 13:59
kupfe* 32:58
kupfer 32:58
kurs 32:65
kurve* 9:36 21:35
kurven 9:36 21:35
kurz 2:41 8:18 21:20
kurza* 27:64
kurzatmig 27:64
kurze 21:58
kurze* 3:27 17:26 29:26
kurzen 29:64
kurzes 3:38 17:37
kurzf* 17:20 18:19 23:38
kurzfilm 17:26 18:24 23:25
kurzfilme 23:57
kätzc* 32:58
kätzchen 32:58
könig 31:87
könig* 31:37 32:36
königin 32:62
königsflügel 31:64
körni* 5:71
körnig 5:71
körnu* 30:69
körnung 30:69
körpe* 16:65
körperhaltung 16:65
kühls* 32:62
kühlschrank 32:62
küken 32:62
kümme* 23:68
kümmert 23:68
künst* 22:73
künstlich 22:59
künstlichen 22:68
kürbi* 26:65
kürbissuppe 26:65
kürze 6:61
kürze* 6:66
kürzen 6:66
küste 10:85
küste* 10:64
küstenlinie 10:64
label 20:66
label* 32:62
labels 32:62
lacki* 30:65
lackieren 30:65
lade 17:74
laden 18:58
lag 3:69
lager* 18:26 32:49
lagere 32:62
lagerhalle 18:62
lagern 32:56
lamp 13:65
lampe 13:70
lampe* 13:57
lampen 13:57
land 10:35 14:34
landl* 18:66
landlord 18:66
lands 21:63
landu* 21:58
landung 21:58
lang 4:33 28:37
lange* 14:36 32:32
langen 14:62
langer 32:54
langu* 29:53
language 29:48
languages 29:54
lap 27:76
lasse 21:48 22:18
late 19:60
laufe* 21:19 27:20 32:36
laufen 21:19 27:20 32:36
laufs* 27:71
laufschuhe 27:71
lauft* 27:80
lauftempo 27:71
lauftraining 27:77
laufz* 27:70
laufzeit 27:70
launc* 23:27 24:56
launch 23:27 24:56
laut 12:58
lauts* 12:80
lautsprecher 12:72
lautstärke 12:74
layou* 25:87
layout 25:87
lead 16:31 17:28 20:19
leads 28:70
learn 29:30
leave 25:36 28:37
leave* 0:60
leaves 0:60
leavi* 7:39 13:35
leaving 7:39 13:35
leben 10:67
leben* 32:55
lebendig 32:55
lectu* 2:79
lecture 2:75
lectures 2:69
led 13:55
leder 32:60
leder* 11:78
lederhart 11:78
leeds 1:66
leer 24:49
leere 32:71
leere* 12:55
leeren 12:55
leers* 18:62
leerstehende 18:62
left 3:50 12:27
lefto* 26:84
leftover 26:78
leftovers 26:79
leg 30:75
legal 31:75
legs 9:24 30:54
leich* 25:39 28:34
leichten 28:58
leichter 25:67
leim 30:67
leine 32:55
leine* 15:62
leinen 15:62
leinw* 23:77
leinwand 23:77
leise* 12:63
leises 12:63
leist* 30:66
leiste 30:66
leite 16:55
lengt* 5:19 15:21 17:20 32:20
length 5:19 15:21 17:20 32:20
""",
"""
lenke* 9:63 25:19
lenken 25:60
lenker 9:81
lens 5:73
lerne 2:50 29:25
lerne* 2:61 29:21
lernen 2:61 29:21
lernk* 2:75
lernkarten 2:75
lernp* 2:75
lernpause 2:66
lernplan 2:68
lerns* 2:80
lernstoff 2:80
lernt* 2:67
lerntechnik 2:67
lernz* 2:63
lernzettel 2:63
lesba* 25:84
lesbar 25:80
lesbarkeit 25:75
lese 14:38 28:36
lesen 2:62
lesso* 2:27 32:46
lesson 32:64
lessons 2:65
let 16:34 18:35
lette* 25:60
letters 25:60
lettu* 0:70
lettuce 0:70
letzt* 4:35 27:36
letzten 4:35 27:36
leuch* 8:67
leuchten 8:72
leuchtende 8:71
leuchtet 8:33 32:36
leute 17:75
level 10:63
level* 12:74
levels 12:74
libra* 32:62
library 32:62
licen* 23:83
license 23:78
licensing 23:68
licht 13:33
licht* 8:48 13:36
lichtjahre 8:72
lichtpunkte 8:66
lichtquelle 13:62
lichtquellen 13:64
lichtsetzung 13:59
lichtstrahl 8:62
lid 11:61
liebe* 14:63
lieber 14:63
lied 3:79
liedt* 3:64
liedtext 3:64
liege* 32:57
liegestuhl 32:57
liegt 14:59
liest 25:61
lift 32:71
light 8:21 13:42
light* 13:28 32:34
lighthouse 24:20 32:50
lighting 13:33 32:44
lightning 14:67
lights 8:34 13:34
like 3:38 27:32
linen 15:77
lines 5:24 12:27 16:26
linin* 15:61
lining 15:61
links 3:35 12:37
linse 5:73
list 24:63
liste 24:76
lit 13:64
live 32:62
lizen* 23:67
lizenz 23:67
load 9:35 11:40
loaf 7:84
locat* 18:64
location 18:57
locations 18:77
lock 5:25 6:25 32:27
locke* 1:20 7:41 15:21
locker 7:75
lockere 15:65
lockers 1:64
logo 25:80
lohnt 31:62
longe* 19:27 23:25 27:25
longer 19:27 23:25 27:25
look 5:18 20:31 21:19
looki* 13:60
looking 13:60
looko* 28:70
lookout 28:70
loop 21:57 24:27
loopi* 21:72
looping 21:72
loops 24:78
loose 15:69
loose* 0:65
loosen 0:65
lose 6:36 32:36
losin* 6:58
losing 6:58
loud 12:66
loude* 12:48 14:23
louder 12:34 14:32
loudest 12:56
low 5:57
lower 0:37 15:39
lowli* 5:64
lowlight 5:64
luft 9:38 27:36
luftb* 11:25 32:50
luftballon 32:57
luftblasen 11:34 32:37
luftd* 14:67
luftdruck 14:67
luftf* 14:66
luftfeuchtigkeit 14:66
luftp* 9:65
luftpumpe 9:65
luftz* 32:59
luftzug 32:59
lugga* 1:54 32:25
luggage 1:54 32:25
lumin* 13:61
luminance 13:61
lumps 26:61
lunar 32:57
lunch 16:22 26:52
lunch* 14:67
lunchtime 14:67
lyric* 3:78
lyrics 3:78
länge* 14:25 19:25 27:27
länger 14:36 19:35
längere 27:67
läufe* 27:41 31:43
läufer 27:36 31:39
läuferfigur 31:69
läuferin 27:67
läuft 7:27 21:26 24:25
löche* 0:63
löcher 0:63
löse 4:35 30:36
löst 3:25 11:26 32:26
lücke 6:77
machi* 15:54 32:28
machine 15:54 32:28
macht 32:41
made 32:62
magaz* 25:64
magazine 25:64
magne* 32:75
magnetic 32:65
magnets 32:69
mahlz* 26:72
mahlzeit 26:64
mahlzeiten 26:59
mail 32:56
maili* 32:67
mailing 32:67
main 4:23 25:52
maint* 27:73
maintain 27:73
mainz 1:68
makro* 5:59
makroaufnahmen 5:59
mal 5:58
mana 32:60
manag* 20:54
manages 20:54
manch* 8:39 10:20 32:20
manche 8:50 32:25
manchmal 10:62
mante* 20:73
mantel 20:73
map 14:19 28:61
marat* 27:78
marathon 27:78
marbl* 32:58
marble 32:58
marin* 10:64
marine 10:64
marke* 28:73
markers 28:73
marki* 28:64
markiere 20:59
markierte 28:59
markierung 28:73
markierungen 28:59
mars 8:65
masch* 15:78
maschine 15:78
mascu* 29:61
masculine 29:61
maser* 30:64
maserung 30:64
mash 32:55
mask 22:76
maske 22:84
match 20:36 22:35
match* 22:62
matchmove 22:62
mate 31:79
mater* 22:62
material 22:62
matt 31:83
matte 22:59
meal 26:69
mean 24:39 29:33
meani* 29:66
meaning 29:66
measu* 32:57
measures 32:57
mecha* 32:53
mechanical 32:53
meer 10:62 32:23
meere* 10:65
meeresspiegel 10:65
meerw* 10:74
meerwasser 10:68
meerwassers 10:62
meet 32:50
meeti* 16:57
meeting 16:57
mehl 7:41 26:36
mehls* 26:61
mehlschwitze 26:61
mehre* 20:25 27:25 29:26
mehrere 20:36 27:35
mehreren 29:64
mehrt* 28:68
mehrtagestour 28:56
mehrtägige 28:60
mehrz* 29:69
mehrzahl 29:69
meile* 19:62
meilensteine 19:62
meine* 4:25 30:25 32:26
meines 4:25 30:25 32:26
melde* 24:78
meldet 24:78
melod* 3:84
melodie 3:80
melodien 3:62
melody 3:75
membe* 32:73
members 32:62
membership 32:62
memor* 2:87
memorise 2:80
memorization 2:68
memorize 2:67
memory 2:77
menu 25:71
menü 25:72
merke 2:26 27:27 29:28
merke* 2:37 29:39
merken 2:37 29:39
merkt 14:60
mesh 22:62
messa* 24:66
message 24:66
messb* 26:67
messbecher 26:67
messe 27:58
messi* 32:59
messing 32:59
metal 32:76
meteo* 8:79
meteor 8:75
meteors 8:66
meter* 27:75
metern 27:75
metho* 24:73
methoden 24:62
methods 24:62
metro* 3:62
metronome 3:62
micro* 12:64 32:19
microphone 12:64 32:19
middl* 7:59 31:20
middle 7:77
middlegame 31:61
midni* 1:63
midnight 1:63
miete* 32:57
mieten 32:57
mietv* 32:62
mietvertrag 32:62
mikro 12:65
mikro* 12:66
mikrofon 12:66
milch* 8:65
milchstraße 8:65
milde* 26:59
mildern 26:59
mile 27:78
miles 27:76
miles* 19:65
milestones 19:65
milky 8:56
mill 18:56
mimik 16:75
mind 2:59
mine 32:60
minia* 32:64
miniature 32:64
minim* 25:63
minimalist 25:63
minor 3:61
mint 0:64
minut* 1:43
minute 21:58
minuten 1:42
minutes 1:65
minze 0:56
mirro* 32:56
mirrors 32:56
misch* 12:77
mische 12:59
mischen 12:61
mischpult 12:67
miss 1:38 25:38
misse* 1:54 2:25
missed 1:54 2:25
missi* 6:34 24:37
missing 6:34 24:37
misst 32:73
mist 14:61
mista* 32:60
mistakes 32:60
mitne* 14:79
mitnehmen 14:79
mitsc* 21:60
mitschwingen 21:60
mitsi* 3:79
mitsingen 3:79
mitsu* 3:64
mitsummen 3:64
mitta* 0:27 19:49
mittag 19:59
mittags 0:67
mittagspause 19:58
mitte 7:78
mitte* 31:65
mittelspiel 31:65
mix 7:18 32:31
mixer 12:65
mobil 25:58
mobil* 25:84
mobile 25:81
mobilgeräte 25:67
mocku* 25:65
mockup 25:65
model* 11:26 22:52
modeling 22:62
modellieren 11:62
modellierung 22:62
monar* 32:62
monarch 32:62
monat* 32:53
monate 32:53
mond 8:73
monde 8:65
monit* 12:65
monitor 12:65
monoc* 25:62
monochrome 25:62
monol* 4:77
monolog 4:67
monologue 4:65
monst* 22:59
monster 22:59
monta* 6:39 19:34
montag 19:59
montage 6:68
moon 8:68
moons 8:72
morge* 14:43 19:21
morgen 14:49 19:23
morgenfrüh 19:63
morgens 8:19 10:19 14:40
morni* 10:27 14:50
morning 10:27 14:50
motio* 21:59
motion 21:59
motiv 5:35 18:25
motiv* 4:51
motivates 4:63
motivation 4:72
motivbesichtigung 18:56
motive 4:50 5:27
motiven 19:58
motives 4:61
motivsuche 18:68
mount* 28:64
mountain 28:66
mountains 14:26 28:52
move 31:46
movem* 5:20 16:41 21:20
movement 16:53 21:26
movements 5:62
moves 10:36 31:37
movie 23:78
movie* 23:64
movies 23:64
movin* 22:30
moving 22:30
muddy 28:65
muffi* 7:81
muffins 7:81
muffl* 12:74
muffled 12:74
mug 11:80
mugs 11:64
mulch 0:57
musch* 10:74
muscheln 10:74
museu* 32:70
museum 32:57
museums 32:62
music 3:38 32:33
music* 3:64
musical 3:64
musik 32:65
mutte* 29:69
muttersprachler 29:69
mysel* 2:73
myself 2:73
männl* 29:63
männlich 29:63
mänte* 20:54
mäntel 20:54
möbel 30:62
möcht* 18:60
möchten 18:60
mögli* 28:67
möglich 28:67
mündl* 2:62
mündliche 2:62
münze 32:65
münze* 32:62
münzen 32:62
müsse* 19:35 20:38
müssen 19:35 20:38
nachb* 6:26 12:27 23:27
nachbarländern 23:66
nachbearbeiten 12:65
nachbearbeitung 6:64
nachh* 2:25 12:52
nachhall 12:73
nachholen 2:61
nachs* 3:62
nachsingen 3:62
nacht 5:24 7:30 14:25
nacht* 8:40
nachtaufnahme 5:64
nachtaufnahmen 18:62
nachthimmel 8:82
nachträglich 22:71
nachts 5:62
nachtszene 13:52
nachtzug 1:62
nachv* 4:62
nachvollziehbare 4:62
nachw* 17:62
nachwuchs 17:62
nadel 15:84
nahau* 5:73
nahaufnahme 5:73
nahen* 14:71
nahenden 14:58
nahendes 14:63
naht 15:84
nahtl* 6:59
nahtlos 6:59
nail 30:57
nails 30:75
name 32:60
narra* 4:54 12:24
narrative 4:65
narrator 4:39 12:33
nass 14:63
nasse 32:57
nasse* 32:61
nasser 32:61
nativ* 29:59
native 29:59
natur* 16:60 29:21
natural 16:60 29:21
natür* 16:29 21:49
natürlich 21:72
natürlicher 16:65
natürlicheren 21:62
navig* 25:68
navigate 10:27 25:52
navigation 25:76
near 10:26 32:25
neatl* 15:64
neatly 15:64
nebel 14:75
neben 8:66
neben* 17:75
nebenrolle 17:75
nebul* 8:65
nebula 8:65
needl* 15:75
needle 15:72
needles 15:68
needs 7:35 19:37
negat* 27:52
negative 27:52
negot* 23:58
negotiate 23:58
nehme 12:73
nehme* 1:36 17:38
nehmen 1:36 17:38
nervo* 16:64
nervous 16:64
neste* 6:28 24:53
nested 6:28 24:53
neue 19:36 32:35
neuer 32:70
neuer* 0:67
neuerdings 0:67
new 32:41
niede* 14:64
niederschlag 14:64
niedr* 10:65
niedrigwasser 10:65
night 5:28 8:28
night* 8:62
nightfall 8:62
nimmt 15:67
noise 12:63 32:20
noisy 12:38 32:37
noon 14:77
nordb* 0:61
nordbalkon 0:61
nords* 10:59
nordsee 10:59
norma* 12:65
normalisiere 12:65
north 32:62
notat* 3:53
notation 3:53
note 3:32 17:38
noten 3:62
noten* 3:74
notenblatt 3:64
notenkopf 3:62
notes 2:67
nothi* 2:60
nothing 2:60
notiz* 2:77
notizen 2:77
noun 29:76
nouns 29:61
nudel* 26:70
nudeln 26:70
null 24:67
numbe* 32:58
numbers 32:58
numer* 32:56
numerals 32:56
numme* 32:62
nummeriert 32:62
nutze 5:62
nutze* 2:38 25:35
nutzen 2:66
nutzer 25:60
nächs* 2:20 7:37 28:21
nächsten 2:20 7:37 28:21
nägel 30:65
nähe 15:60 32:19
nähen 15:62 32:20
nähma* 15:75
nähmaschine 15:75
nährs* 0:65
nährstoffe 0:65
nähte 15:63
nähte* 15:65
nähten 15:65
oben 32:57
oberf* 30:47
oberfläche 30:47
objec* 22:52
objects 22:52
objek* 5:40 22:42
objekt 22:61
objekte 22:65
objektentfernung 22:63
objektiv 5:76
obser* 8:60
observe 8:60
ocean 10:79
ofen 7:58 11:29
ofenb* 11:62
ofenbrand 11:62
off 0:27
offen* 10:34 15:39
offene 15:66
offener 10:57
offer 32:62
offsh* 10:62
offshore 10:62
oft 32:36
often 0:26 9:27 27:27
ohr 3:62
ohrst* 32:55
ohrstecker 32:55
ohrwu* 3:78
ohrwurm 3:78
oil 26:40 30:35
oktob* 28:67
oktober 28:67
old 32:62
older 20:73
olymp* 32:53
olympischen 32:53
once 8:26 31:51
onion* 26:81
onions 26:81
onlin* 1:27 23:26 32:24
online 1:27 23:26 32:24
only 14:61
open 4:20 10:21 11:21 17:21
openi* 4:21 6:21 31:42
opening 4:24 6:23 31:37
openings 31:58
oppon* 31:74
opponent 31:74
optic* 32:62
optical 32:62
optio* 24:58
optional 24:58
optis* 25:62
optisch 25:62
orbit 8:82
orbit* 8:66
orbits 8:66
orchi* 0:55
orchid 0:55
order 29:53 32:25
ordin* 32:59
ordinary 32:59
ordne 6:36 25:40
organ* 17:22 20:42 32:21
organise 20:67
organisiere 32:59
organisiert 17:38 20:38
origi* 32:62
origin 32:62
ort 18:57
ortsw* 19:62
ortswechsel 19:62
osten 8:53
outdo* 0:21 12:19 18:20 22:19
outdoor 18:62
outdoors 0:27 12:24 22:25
outfi* 20:82
outfit 20:81
outfits 20:70
outgr* 0:66
outgrow 0:66
outli* 4:60
outline 4:60
outpu* 24:67
output 24:67
outsi* 0:33 24:35
outside 0:33 24:35
oven 7:78
ovenp* 7:64
ovenproof 7:64
over 27:25 31:23
overc* 14:63
overcast 14:63
overe* 5:61
overexposed 5:61
overl* 26:61
overly 26:61
overn* 28:35
overnight 28:35
overs* 23:67
overseas 23:67
overw* 0:65
overwatering 0:65
own 12:38 31:35
owner 18:71
owns 18:75
oxfor* 1:56
oxford 1:56
oxyge* 10:64
oxygen 10:64
ozean 10:77
paar 27:64
pace 27:85
pacin* 6:36 27:37
pacing 6:36 27:37
pack 28:64 32:19
paddi* 1:66
paddington 1:66
padlo* 32:65
padlock 32:65
page 25:72
pages 32:61
paint 22:55
pair 25:72
paket 32:69
palet* 25:78
palette 25:78
palin* 32:45
palindrome 32:45
pan 5:24 26:53
pants 15:62
paper 32:81
papie* 32:80
papier 32:80
param* 24:80
parameter 24:73
parameters 24:69
parce* 32:73
parcel 32:73
park 14:19 18:44 32:18
parki* 18:53 32:25
parking 18:53 32:25
parkp* 18:74
parkplätze 18:74
parro* 32:61
parrot 32:61
part 10:34 28:39
parti* 22:73
particles 22:81
partikel 22:78
partitur 3:62
pass 1:22 22:25
passe 25:78
passed 31:63
passen 3:22 32:20
passende 17:60
passenden 23:64
passenger 1:74
passi* 4:32 19:34
passiert 19:58
passiv 4:54
passp* 32:78
passport 32:78
passw* 32:58
passwort 32:58
past 29:74
pasta 26:79
pastr* 7:70
pastry 7:70
patch 9:63
path 21:27 28:51
paths 28:75
patt 31:69
patte* 15:71
pattern 15:71
pauke* 2:76
pauken 2:76
pause 6:38 27:32
pause* 6:19 19:61
pausen 6:19 19:61
pawn 31:86
pawns 31:66
peak 28:69
peaki* 12:63
peaking 12:63
peaks 28:61
pedal 9:68
pedal* 9:86
pedale 9:82
pedals 9:80
pegel 12:70
pegle 12:62
pen 32:62
penci* 32:69
pencil 32:55
pencils 32:62
pendu* 32:58
pendulum 32:58
peppe* 26:61
pepper 26:61
per 21:59
percu* 3:67
percussion 3:67
perfe* 29:71
perfect 29:71
perfo* 16:55 17:24
perforated 32:62
performance 16:82
performances 16:56
performer 17:71
performers 16:39 17:36
perio* 20:71
period 20:71
permi* 18:79
permission 18:77
permissions 18:67
permit 18:74
perso* 5:20 13:21 20:20 32:18
person 5:26 13:27 20:25
personalausweis 32:56
persp* 22:73
perspective 22:62
perspektive 22:62
perüc* 20:62
perücke 20:62
pests 0:63
pfad 21:25 28:53
pfade 28:66
pfann* 26:84
pfanne 26:84
pfeff* 26:73
pfeffer 26:73
pfeif* 12:33 32:36
pfeifen 12:55
pfeift 32:62
pflan* 0:77
pflanze 0:72
pflanzen 0:62
phone 32:66
photo* 5:48
photograph 5:29 20:24 32:24
photography 5:34 19:35
photos 5:73
phras* 29:63
phrases 29:63
physi* 2:66
physics 2:66
piano 3:50 32:30
pick 12:37 17:33
picku* 19:64
pickups 19:64
picni* 14:56
picnic 14:56
pictu* 5:48 6:31
picture 6:69
pictures 5:76
piece 31:70
piece* 30:20 31:58
pieces 30:20 31:58
piept 32:62
pier 10:57
pig 32:62
pilot 30:63
pilze 26:66
pin 31:62
pinch 0:59
pine 30:55
pinho* 11:61
pinholes 11:61
pins 15:62
pitch 3:38 23:38
pizza 7:68
pizza* 7:60
pizzateig 7:60
place 13:68
plaka* 25:50 32:26
plakat 25:71
plakate 32:62
plan 32:22
plane 19:25 32:24
plane* 8:77
planen 19:66
planer 30:65
planet 8:78
planeten 8:83
planetenring 8:66
planets 8:80
plank 30:74
plank* 30:65
planks 30:65
plann* 19:71
planning 19:71
plant 32:58
plant* 0:79
plants 0:79
planu* 19:62
planung 19:62
plast* 32:62
plastik 32:62
platf* 1:66 23:18
platform 1:81
platforms 23:68
platt 9:64
platt* 23:66
plattformen 23:66
platz 32:52
platz* 11:23 13:26 15:28
platziere 13:62
platzt 11:32 15:39
play 3:20 17:59
playb* 6:41 12:42
playback 6:41 12:42
playh* 6:62
playhead 6:62
playi* 3:35 32:36
playing 3:35 32:36
plot 4:80
plura* 29:74
plural 29:74
plywo* 30:71
plywood 30:71
point 32:62
poles 28:67
polis* 30:65
polishing 30:65
pool 32:65
poor 0:63
pop 32:56
porce* 11:68
porcelain 11:68
porto 32:56
portr* 5:58 17:21
portrait 5:68
porträt 5:38 17:38
portu* 29:63
portugiesischen 29:63
porze* 11:36 32:38
porzellan 11:36 32:38
pose 21:72
posen 21:73
poses 21:79
posit* 13:59
position 13:59
post 17:20 22:60
posta* 32:62
postage 32:62
postc* 32:56
postcard 32:56
poste* 25:57 32:18
poster 25:57 32:18
postf* 32:67
postfiliale 32:67
postp* 6:64
postproduction 6:64
postu* 16:67
posture 16:67
pot 7:29 11:28
pots 32:53
potte* 11:56 32:24
potted 0:66
potter 11:74
pottery 11:52 32:34
potterywheel 11:62
potti* 0:64
potting 0:64
power* 32:62
powers 32:62
pract* 3:25 29:20 32:24
practice 29:21 32:30
practise 3:20 29:20 31:21 32:19
practising 3:61
preci* 32:61
precisely 32:61
predi* 4:39 14:36
predict 14:62
predictable 4:67
premi* 23:71
premiere 23:86
premises 18:75
prepa* 2:37 19:40
prepare 2:37 19:40
prese* 29:71
present 29:71
press* 9:24 14:52
pressure 9:24 14:52
preve* 11:27 13:24 32:25
prevent 11:27 13:24 32:25
price 32:59
prima* 25:64
primary 25:64
princ* 19:71
principal 19:71
print 2:34 25:33
print* 32:62
printed 32:62
priva* 18:75
privatem 18:68
privaten 18:60
pro 2:24 21:25 27:28
probe 16:86
probe* 16:77
proben 16:77
probt 16:58
produ* 19:79
production 19:75
produktionstage 19:62
profi* 13:55
profile 13:55
progr* 24:79
program 24:81
programm 24:83
programmcode 24:61
programmfehler 24:65
programmieren 24:77
programmierung 24:67
programming 24:40 32:37
promo* 31:63
promote 31:63
prono* 29:71
pronounce 29:71
pronu* 29:74
pronunciation 29:74
proof 7:68
proof* 7:64
proofing 7:64
prope* 18:76
property 18:76
prota* 4:83
protagonist 4:83
prote* 0:37 31:39
protect 0:37 31:39
proto* 25:76
prototyp 25:67
prototype 25:65
protr* 32:62
protractor 32:62
prüfe 1:21 12:21 18:21 24:20
prüfu* 2:68
prüfung 2:48 32:30
prüfungen 2:72
prüfungsangst 2:63
prüfungsstoff 2:69
prüfungsvorbereitung 2:61
publi* 18:31 23:51
public 18:69
publikum 23:78
pucke* 15:59
puckering 15:59
puffe* 19:71
puffer 19:71
pull 8:36 10:38
pullo* 32:63
pullovers 32:63
pump 9:61
pumpt 5:76
punct* 9:74
puncture 9:64
punctured 9:64
punkt* 8:60
punkte 8:60
puppy 32:68
purpo* 32:62
purpose 32:62
puste 27:64
put 11:66
puzzl* 32:62
puzzleteile 32:62
pytho* 24:74
python 24:74
quart* 32:62
quartz 32:62
queen 31:79
quell* 24:72
quellcode 24:72
quer 31:66
quest* 29:62
questions 29:62
quick 6:38 26:35
quick* 26:63
quickly 26:63
quiet 1:40 12:20 18:19
quiet* 9:40 16:39
quieter 16:70
quietschende 9:66
quietscht 9:58
quiz 2:67
rabbi* 32:62
rabbit 32:62
race 27:81
rad 9:75
radar 14:54
radfa* 9:56
radfahren 9:56
radie* 32:72
radieren 32:66
radiergummi 32:57
radsp* 9:62
radsport 9:62
radwe* 9:62
radweg 9:62
rail 1:60
railc* 1:66
railcard 1:66
railw* 1:79
railway 1:79
rain 14:82
rainc* 14:70
raincoat 14:70
rainy 14:67
raise* 0:65
raised 0:65
raket* 8:65
rakete 8:65
ramps 32:59
rand 11:81
range 24:55
raste* 25:65
raster 25:65
ratha* 18:60
rathaus 18:60
ratio 13:63
rattl* 9:76
rattle 9:64
rattling 9:66
rau 30:64
raum 12:24 13:25 32:24
raupe* 0:63
raupen 0:63
rausc* 12:81
rauschen 12:81
raw 7:73
reach 8:25 23:23 28:36
react* 16:60
reaction 16:60
read 32:18
reada* 25:80
readability 25:77
readable 25:66
reade* 25:59
reader 25:59
readi* 2:56
reading 2:56
reagi* 24:78
reagiert 24:78
real 22:58
reali* 22:79
realistic 22:79
rear 9:73
rearr* 6:38 19:36
rearrange 6:38 19:36
recal* 2:74
recall 2:74
reced* 10:76
recedes 10:66
receding 10:65
recei* 32:55
receipt 32:55
rechn* 32:66
rechnung 32:58
rechnungsadresse 32:53
recht* 23:34
rechte 23:76
rechts 3:35 12:37
rechtzeitig 28:62
recip* 26:60
recipe 26:60
recla* 30:63
reclaimed 30:63
recog* 32:73
recognise 32:73
recor* 12:76
record 32:54
recorder 12:54
recording 12:83
recut 6:59
recyc* 32:75
recycled 32:75
rede 29:64
redet 4:68
reduc* 12:49 13:18
reduce 12:49 13:18
reef 10:80
reefs 10:68
reel 17:57
refil* 28:58
refill 28:58
refle* 13:71
reflection 13:74
reflections 13:39 22:38
reflective 13:63
reflector 13:81
reflektiert 32:62
reflektor 13:74
reflexe 13:58
reflexionen 13:59
refra* 3:84
refrain 3:84
refus* 7:70
refuses 7:70
regen 14:55 32:22
regen* 14:53 32:33
regenbogen 32:75
regenmenge 14:61
regenschauer 14:62
regenschirm 14:50 32:27
regenwahrscheinlichkeit 14:62
regie 16:75
regie* 16:65
regieanweisung 16:65
regio* 1:82
regionalbahn 1:62
regionalexpress 1:68
regionalzug 1:70
regis* 16:62 32:21
regisseur 16:75
regisseurin 16:67
register 32:62
regne* 14:63
regnen 14:63
regul* 32:58
regularly 32:58
rehea* 16:69
rehearsal 16:54 32:29
rehearsals 16:63
rehearse 16:81
rehearsed 16:57
reich* 1:32
reiche 23:64
reichen 1:61
reicht 1:25 8:24 17:26
reife* 9:76
reifen 9:76
reihe* 20:56
reihenfolge 20:56
reini* 20:20 32:61
reinige 20:20 32:61
reis 26:81
reise 1:64
reißt 11:18 15:66
reißv* 15:66 32:18
reißverschluss 15:66 32:18
rekla* 32:53
reklamieren 32:53
relea* 23:76
release 23:76
reluc* 4:63
reluctant 4:63
remem* 2:27 29:53
remember 2:27 29:53
remov* 6:24 32:28
removal 22:65
remove 6:28 32:32
removing 15:66
rende* 22:84
render 22:67
rendering 22:76
rendern 22:66
renew 32:70
renew* 32:67
renewal 32:67
renne* 27:75
rennen 27:75
rennr* 9:58
rennrad 9:58
rent 18:53 32:24
rente* 18:60
rented 18:60
repai* 30:65
repair 30:65
repar* 15:38 30:36
repariere 15:66
reparieren 30:62
repel 0:37 32:34
repet* 2:52 3:25
repetition 2:73
repetitive 3:60
repla* 22:42
replace 22:42
replacement 1:36 22:33
repor* 29:59
reported 29:59
repot 0:76
repot* 0:65
repotting 0:65
requi* 1:21 17:22 19:20 29:20
require 1:26 17:28 29:25
required 19:64
rerea* 2:70
rereading 2:70
resch* 19:67
reschedule 19:67
rescu* 32:58
rescue 32:58
reser* 1:81
reservation 1:77
reservations 1:60
reserve 1:60 19:19
reserved 1:65
reservieren 1:75
reservierter 1:65
reservierung 1:74
resol* 8:63
resolve 8:63
respo* 24:36 25:38
responding 24:61
responsive 25:65
resta* 27:65
restart 27:65
reste 26:73
resti* 21:65
resting 21:65
restr* 16:78
restrained 16:74
restraint 16:62
resum* 17:39 27:40
resume 17:39 27:40
retai* 2:61 32:19
retain 2:61 32:19
retre* 10:71
retreat 10:71
retri* 2:66
retrieval 2:66
rette 26:76
rette* 26:74
retten 26:60
rettet 26:67
retur* 1:25 32:35
return 1:28 32:41
returning 24:55
retus* 22:79
retusche 22:65
retuschieren 22:74
reuse 24:35 26:40
revea* 4:81
reveal 4:81
rever* 6:29 12:50
reverb 12:70
reverse 6:65
revie* 2:40 32:31
review 2:40 32:31
revis* 2:83
revise 2:66
revision 2:82
revol* 32:57
revolving 32:57
rezep* 26:67
rezept 26:67
rhyth* 3:65
rhythm 3:78
rhythmus 3:40 16:21 27:19
rice 26:84
richt* 1:25 13:26 25:26
richte 13:37 25:37
richtigen 1:61
rid 12:35 13:37
rides 9:54
ridge 28:73
ridge* 32:77
ridged 32:72
ridges 32:62
ridin* 9:63
riding 9:63
riech* 32:79
riecht 32:79
riff 10:76
riggi* 21:72
rigging 21:72
right 9:24 12:29 17:24
right* 23:82
rights 23:82
rigid 32:58
rille* 30:63
rillen 30:63
rim 9:37 11:35
ringe 8:35 32:34
rings 8:65
rippl* 6:65
ripple 6:65
rise 7:84
rises 10:38 14:35
risin* 7:62
rising 7:62
risse 11:67
ritze* 9:76
ritzel 9:76
rival 4:64
river 28:66
rocha* 31:82
rochade 31:82
rochi* 31:71
rochieren 31:71
rocke* 8:62
rocket 8:62
rocki* 30:70
rocking 30:70
rocks 10:53
rocky 8:36 28:39
roh 7:65
rohfa* 6:60
rohfassung 6:60
rohst* 32:56
rohstoffe 32:56
rohto* 11:65
rohton 11:65
role 17:52 32:26
rolle 16:25 17:47
rolle* 17:32
rollen 0:26 17:26 20:25
rollenarbeit 16:64
rollenbeschreibung 17:57
rolls 7:54 28:25
rollt 0:67
roman 32:56
rook 31:84
rooks 31:56
room 5:34 12:38
rooms 5:60
roots 0:81
rosen 0:65
roses 0:75
rosma* 0:55
rosmarin 0:55
rote 28:60
rotem 11:63
rotos* 22:80
rotoscoping 22:69
rotoskopie 22:70
rough 30:69
rough* 6:63
roughcut 6:63
round 32:59
route 28:84
roux 26:61
rubbe* 32:62
rubber 32:62
rubbi* 9:71
rubbing 9:71
rubs 9:58
rucke* 6:35 21:36
ruckelt 6:35 21:36
ruckl* 6:65
ruckler 6:65
rucks* 28:69
rucksack 28:69
ruhe 32:58
ruhen 7:70
ruht 7:65
rules 29:67
run 23:18 27:33
rund 32:59
runde 17:26 27:51
runde* 27:55
runden 27:55
runne* 27:78
runner 27:66
runners 27:71
runni* 27:83
running 27:83
runti* 24:65
runtime 24:65
rushe* 3:60
rushed 3:60
rushi* 3:71
rushing 3:71
rust 32:66
rusty 32:65
rutsc* 21:71
rutschen 21:62
rutscht 21:60
rände* 15:65
ränder 15:65
räume 18:62
rückb* 4:75
rückblende 4:75
rückf* 1:64
rückfahrt 1:64
rückg* 24:60
rückgabewert 24:60
rückw* 31:68
rückwärts 31:68
rühre* 7:37 26:36
rühren 7:37 26:36
saddl* 9:78
saddle 9:78
safel* 32:62
safely 32:62
safes* 28:62
safest 28:62
sagen 14:64
salat 0:63
salt 10:27 26:27 32:25
salty 0:21 26:59
salz 26:85
salzg* 10:62
salzgehalt 10:62
salzi* 10:38 26:36
salzig 10:38 26:36
salzw* 10:75
salzwasser 10:75
samen 0:60
sand 10:48 30:37
sandb* 10:70
sandbank 10:70
sandi* 30:65
sanding 30:65
sandp* 30:59
sandpaper 30:59
sandu* 32:55
sanduhr 32:55
sanft 6:58
satel* 8:74
satellit 8:65
satellite 8:62
satte* 9:81
sattel 9:81
satur* 8:56
saturn 8:56
satz 29:46 32:20
satzb* 29:63
satzbau 29:63
satze* 29:74
satzende 29:74
satzs* 29:63
satzstellung 29:63
saube* 12:37 32:38
sauber 12:37 32:38
sauce 26:87
sauer* 7:37 10:38
sauerstoff 10:65
sauerteig 7:64
saum 15:70
saumz* 15:63
saumzugabe 15:63
save 24:40
savin* 32:55
savings 32:55
saw 30:80
sawdu* 30:58
sawdust 30:58
scale 3:61
scale* 3:64
scales 3:64
scan 25:76
scene 4:21 16:21 20:21
scene* 19:61
scenes 19:61
schac* 31:73
schach 31:64 32:21
schachbrett 31:62
schacheröffnung 31:51
schachfigur 31:62
schachfiguren 31:67
schachmatt 31:69
schachspiel 31:64
schachzug 31:62
schaf* 19:36 27:23
schaffe 1:27 27:25 28:26
schaffen 19:60 27:20
schal 32:60
schal* 9:34 11:42
schale 11:87
schalte 9:63
schalten 9:79
schaltfläche 25:65
schaltflächen 25:64
schaltung 9:67
schar* 5:58 26:21
scharf 5:49 26:26
scharfstellen 5:62
schat* 13:68
schatten 13:64
schattenlampe 13:58
schattenwurf 13:65
schau* 16:39 17:32
schaum 10:55
schauspiel 16:62
schauspieler 16:20 17:61
schauspielerin 17:66
schauspielerkleidung 20:63
schauspielern 16:76
schauspielprobe 16:55
sched* 19:86
schedule 19:84
schedules 19:65
scheduling 19:75
schei* 11:21 13:57
scheibe 11:63
scheinwerfer 13:74
scher* 11:36 32:33
scherben 11:62
schere 32:56
schie* 32:62
schiefgehen 32:62
schil* 32:62
schildkröte 32:62
schir* 14:73
schirm 14:73
schlafen 10:38 28:36
schlaff 0:67
schlagen 31:81
schlagschatten 13:64
schlagzeug 3:67
schlangen 32:59
schlapp 0:79
schlauch 9:60
schlecht 25:53 29:27
schleife 24:67
schleifen 30:65
schleifpapier 30:62
schleift 9:36 32:36
schli* 24:59
schließt 24:59
schlu* 4:50 6:24
schluss 4:50 6:24
schlä* 9:38 32:34
schläft 32:58
schläuche 9:65
schlü* 21:67 32:18
schlüpfen 32:62
schlüsselbilder 21:78
schlüsselbildern 21:65
schmu* 20:62
schmuck 20:62
schnecken 0:75
schneckenschutz 0:63
schnee 14:53 32:26
""",
"""
schneeflocken 14:59
schneide 6:36 15:38
schneiden 6:67
schnellen 3:59
schneller 3:35 29:35
schnellsten 28:64
schni* 6:60
schnitt 6:43 32:40
schnitte 6:75
schnittfolge 6:62
schnittmarken 6:57
schnittmuster 15:74
schnittprogramm 6:69
schnittpunkt 6:62
schnittsoftware 6:64
schnü* 32:58
schnürsenkelknoten 32:58
schon 4:27
schra* 30:83
schraube 30:66
schrauben 30:80
schraubzwingen 30:56
schre* 4:55
schreibe 4:60 24:21
schreiben 2:40 4:35
schri* 25:66
schrift 25:84
schriftart 25:80
schriftgröße 25:67
schritt 21:61
schritte 21:36 32:36
schru* 11:62
schrumpfen 11:62
schrü* 11:65
schrühbrand 11:65
schub* 32:63
schublade 32:63
schuh* 20:50 32:26
schuhe 20:50 32:26
schul* 2:59
schule 2:59
schur* 4:67
schurke 4:67
schwa* 5:24 6:22 31:23
schwarz 5:34 31:33
schwarze 6:51
schwe* 5:43 22:31
schweben 22:59
schwebenden 22:61
schwebt 22:61
schwenk 5:79
schwenken 5:67
schweren 28:61
schwi* 16:60
schwierige 16:60
schwu* 21:61
schwung 21:61
schäd* 0:63
schädlinge 0:63
schär* 5:62 26:21
schärfe 5:49 26:32
schärfentiefe 5:75
schäu* 32:62
schäumt 32:62
schüs* 11:66
schüssel 11:66
schüt* 0:34 31:39
schütze 0:34 31:39
sciss* 32:65
scissors 32:65
scope 24:58
score 3:33 7:36
scout 18:74
scout* 18:55 32:23
scouting 18:55 32:23
scrat* 30:57
scratches 30:57
scree* 4:22 23:41
screen 22:32 32:32
screening 23:86
screenings 23:74
screenplay 4:81
screens 23:39 25:36
screw 30:63
screw* 30:79
screws 30:79
scrip* 4:47 18:18
script 4:47 18:18
sculp* 11:62
sculpt 11:62
sea 10:82
seal 32:62
seam 15:79
seams 15:66
seash* 10:37 32:35
seashell 32:59
seashells 10:64
seaso* 8:19 26:62
season 26:65
seasoning 26:76
seasons 8:59
seat 1:74
seats 32:60
seawa* 10:74
seawater 10:74
seawe* 10:62
seaweed 10:62
second 11:26
seconds 6:68
secre* 4:75
secret 4:75
see 8:36 10:35
seedl* 0:80
seedlings 0:80
seeds 0:70
seem 32:59
seeta* 10:65
seetang 10:65
sehe 1:37 8:36
sehen 25:63
seide 15:63
seife 32:62
seife* 32:60
seifenblasen 32:60
seine* 8:56
seiner 8:56
seite 12:26 13:25 25:24
seite* 25:49 32:26
seiten 32:62
seitenaufbau 25:58
seitenlayout 25:59
sekun* 6:68
sekunden 6:68
selbe* 32:56
selben 32:56
selec* 17:40 32:36
selected 32:62
selection 17:70
self 17:67
selft* 17:72
selftape 17:72
sell 23:51 32:26
selte* 15:38 32:36
selten 32:62
seltensten 15:65
selts* 29:60
seltsam 29:60
semes* 2:62
semester 2:62
send 17:75
sensi* 27:60
sensible 27:60
senso* 5:76
sensor 5:76
sente* 29:67
sentence 29:82
sentences 12:56
separ* 11:39 26:36
separate 26:62
separating 11:68
seque* 6:79
sequence 6:76
sequenz 6:65
serif 25:62
serve* 1:61
serves 1:61
servi* 1:60 23:20
service 1:77
services 23:63
sessi* 2:37 32:35
sessions 2:37 32:35
setti* 5:33 21:42
setting 21:67
settings 5:56
setup* 19:77
setups 19:77
setze 21:21 22:22 31:23
setze* 29:34 32:35
setzen 29:34 32:35
setzl* 0:65
setzlinge 0:65
sever* 6:64
several 6:64
sew 15:78
sewin* 15:70
sewing 15:70
shade* 22:68
shaded 0:64
shader 22:83
shado* 13:84
shadow 13:80
shadows 13:80
shake 9:65
shaky 5:56
shall* 10:65
shallow 10:65
shapi* 11:75
shaping 11:75
sharp 5:80
sharp* 5:24 30:26 32:27
sharpen 30:56
sharpener 32:55
sharpness 5:56
sheet 19:47
shelf 30:65
shell* 10:74
shellfish 10:64
shells 10:62
shelt* 32:62
shelter 32:62
shift 8:36 19:37
shift* 9:61 14:21
shifting 9:78
shifts 14:67
shine 8:62
shiny 32:57
shirt 20:39 32:40
shirt* 20:58
shirts 20:58
shoes 20:36 27:35
shoot 18:44 19:36
shoot* 19:64
shooting 19:72
shoots 18:64
shop 18:62
shopp* 32:57
shopping 32:57
shore 10:82
shore* 10:72
shoreline 10:72
short 17:31 23:34
short* 6:20 17:32
shorten 6:36 15:24
shorter 9:66
shortlist 17:79
shot 5:26 13:24 22:27
shots 5:19 6:38 19:20
show 14:22 23:21 28:21 32:19
showc* 23:66
showcase 23:66
showe* 14:54 32:24
shower 32:56
showers 14:73
shown 23:75
showr* 17:74
showreel 17:74
shred* 32:71
shredder 32:71
shrin* 11:64
shrinkage 11:64
shutt* 5:74
shutter 5:74
sibli* 4:57
siblings 4:57
siche* 8:21 15:21 22:40
sichel 8:65
sicherheitsseil 22:73
sichern 15:65
sicht 14:61
sicht* 6:55
sichtbaren 6:55
sicil* 31:61
sicilian 31:61
side 13:48 32:25
sides 11:62
sidew* 0:63
sideways 0:63
sie 20:33 25:37
sieht 6:25 8:28 22:26
silbe* 32:63
silber 32:63
silen* 4:21 6:18 16:38
silence 6:55
silent 4:27 16:49
silk 15:63
simil* 29:61
similar 29:61
simme* 26:65
simmer 26:65
simul* 22:80
simulation 22:80
sing 3:77
singi* 3:67
singing 3:67
singu* 29:64
singular 29:64
sink 7:57
sinkt 14:67
sinn 32:60
sinnv* 2:32 27:39
sinnvoll 2:32 27:39
sipho* 32:50
siphon 32:50
sit 1:19 12:19 25:21 32:21
site 18:79
sites 18:62
sitze* 9:61
sitzen 9:61
sitzn* 1:65
sitznummer 1:65
sitzp* 1:79
sitzplatz 1:79
six 19:62
size 25:39 32:33
skele* 21:74
skeleton 21:64
skelett 21:64
skies 14:74
skill* 26:71
skillet 26:71
skin 13:64
skip 9:37 31:33
skipp* 24:63
skipping 24:63
sky 8:34 22:47
skyli* 22:56
skyline 22:56
sleep 8:58
sleep* 1:67
sleeper 1:67
sleev* 15:70
sleeve 15:70
slide 21:40 22:19
slide* 2:53
slides 2:53
slidi* 21:36 32:35
sliding 21:36 32:35
slip 9:73
slipp* 9:40 15:37
slippery 15:63
slipping 9:69
slow 10:36 21:34
slowe* 3:37 27:40
slower 3:37 27:40
slowl* 32:59
slowly 32:59
slugs 0:70
small 0:21 25:38 32:20
small* 9:26 23:25 32:23
smaller 9:26 23:25 32:23
smear* 5:62
smeared 5:62
smell 32:62
smoke 22:77
smoot* 21:29 30:21
smooth 11:18 21:35 30:24
smoothly 5:31 6:35
snapp* 15:60
snapping 15:60
sneak* 27:62
sneakers 27:62
snow 14:36 32:35
snowf* 14:54
snowfall 14:54
soake* 14:58
soaked 14:58
soaki* 26:61
soaking 26:61
soap 32:59
sobal* 24:66
sobald 24:66
sofor* 25:63
sofort 25:63
soft 5:25 13:51
softb* 13:75
softbox 13:71
softboxes 13:59
softe* 13:83
soften 13:83
softw* 24:79
software 24:72
softwareentwicklung 24:68
soil 0:78
solle* 25:63
sollen 25:63
some 32:73
someo* 17:61
someone 17:61
somew* 28:56
somewhere 28:56
somme* 14:60
sommer 14:60
song 3:54 32:24
songw* 3:67
songwriter 3:67
sonne 8:65
sonne* 14:29 19:28
sonnenaufgang 8:33 14:38
sonnenschein 14:66
sonnenuntergang 19:52 28:25
sonni* 14:62
sonnig 14:62
soon 4:24 7:25 23:29
sort 32:62
sorte* 32:69
sorted 32:69
sorti* 17:36 32:39
sortiere 17:62
sortiert 32:62
sound 3:18 12:18
sound* 3:51 32:26
soundeffekte 32:60
sounding 3:63
sounds 3:60
soup 26:80
sourc* 24:60
source 24:60
sourd* 7:81
sourdough 7:81
soße 26:71
space 8:26 25:27 32:25
space* 2:52 8:26
spacecraft 8:62
spaced 2:73
spaci* 25:79
spacing 25:79
spani* 29:56
spanische 29:56
spann* 4:55
spannung 4:49
spannungsbogen 4:64
spare 20:75
spark* 22:65
sparks 22:65
sparr* 32:62
sparrows 32:62
speak* 12:33 29:47
speaker 12:73
speakers 29:71
speaking 29:58
speci* 28:65
special 28:65
speec* 12:60 29:20
speech 12:60 29:20
speed 5:20 9:21 21:21 27:22
speic* 9:32 24:49
speichen 9:71
speicherfehler 24:58
speichern 24:74
spell 32:60
spell* 29:63
spelling 29:63
spend 32:61
sperr* 30:61
sperrholz 30:61
spezi* 22:62
spezialeffekte 22:62
spice 26:56
spice* 26:75
spices 26:75
spieg* 13:52 32:26
spiegel 32:62
spiegelung 13:73
spiel 16:76
spiel* 3:20 16:60
spielen 3:26 16:51
spielweise 16:65
spill 13:60
spin 32:58
spinn* 11:51 32:25
spinning 11:51 32:25
splic* 6:75
splice 6:75
splin* 30:69
splintering 30:58
splinters 30:60
split 6:39 27:19 32:20
split* 30:75
splitter 30:64
splittert 30:59
splitting 30:57
spoke* 9:33 12:32
spoken 12:51 29:27
spokes 9:72
spong* 11:58
sponge 11:58
sport* 32:60
sportverein 32:60
spot 25:72
spotl* 13:74
spotlight 13:74
sprac* 12:33 29:49
sprachaufnahme 12:62
sprache 12:21 29:61
sprec* 12:38 16:19 29:20
sprechen 16:35 29:37
sprecher 12:53
sprechpause 12:63
sprin* 9:22 27:25 31:37
springen 6:20 31:58
springer 31:82
springt 9:86
sprint 27:83
sprints 27:60
sprou* 0:62
sprout 0:62
sprun* 6:38 21:41
sprung 6:38 21:41
spröd* 32:62
spröde 32:62
sprün* 11:74
sprünge 11:74
spur 8:63
squar* 18:21 31:62
square 18:27 31:54
squares 31:66
squea* 32:62
squeak 32:62
stabi* 22:62
stabilisiere 22:62
stadi* 32:57
stadium 32:57
stadt 22:35 32:34
stage 16:67
stagi* 16:75
staging 16:75
stain 30:36 32:35
stale 7:61
stale* 31:73
stalemate 31:73
stami* 27:81
stamina 27:81
stamp 32:62
stamp* 32:62
stamps 32:62
stand 16:26 25:24 32:23
stape* 32:65
stapelt 32:65
stapl* 32:61
stapler 32:61
star 8:74
starg* 8:66
stargazing 8:66
stark* 29:38 32:35
starke 32:57
starken 29:66
stars 8:69
start* 24:28 25:34
starte 23:40 27:38
starten 24:71
starts 16:61
startseite 25:80
startup 24:80
stati* 1:20 5:20 32:26
static 12:35 32:31
station 1:33 32:48
stations 1:64
statisten 17:39 20:36
stativ 5:76
statt 24:64
staud* 0:74
stauden 0:74
stay 28:26 32:40
stays 7:20 10:19 11:21 23:19
stead* 5:19 27:40 30:19
steady 5:19 27:40 30:19
steam 26:67
steck* 15:58
stecken 15:58
steep 28:83
steg 10:59
stehe* 18:58
stehenden 18:58
steht 29:49
steif 16:24 21:49
steig* 27:49
steige 1:65
steigere 27:66
steigern 4:56
steigung 27:70
steil 28:73
steil* 28:74
steile 28:66
steilen 28:61
stein* 7:24 11:53
steingut 11:70
steinhart 7:56
steinzeug 11:60
stell* 9:39
stelle 9:50
stellen 7:60
stellt 32:62
stems 0:64
steps 21:62
stere* 12:73
stereo 12:73
stern* 8:81
sternbild 8:74
sterne 8:69
sternenlicht 8:68
sternschnuppe 8:65
sternschnuppen 8:65
sternwarte 8:66
stew 26:56
stich* 15:78
stiche 15:78
stick 2:20 32:58
stick* 7:42
sticker 32:59
sticking 26:68
sticky 7:62 14:19
stiff 16:35 21:38
stil 20:71
stilv* 20:63
stilvoll 20:63
stimm* 3:21 12:51
stimme 3:22 12:57
stimmen 3:18 12:33 32:31
stir 26:61
stirn 13:74
stitc* 15:85
stitch 15:81
stitched 15:67
stitches 15:73
stock 26:73
stoff 2:26 15:59
stoff* 15:75
stoffkante 15:65
stoffkanten 15:65
stolp* 3:62
stolpere 3:62
stone* 11:36 32:37
stones 32:65
stoneware 11:62
stopm* 21:54
stopmotion 21:54
stops 1:34 24:37
stora* 32:58
storage 32:58
store 20:27 32:51
store* 32:62
stores 32:62
storm 14:81
storm* 14:57
storms 14:57
story 4:73
story* 4:75
storyline 4:65
storytelling 4:65
stove 26:58
straf* 15:67
straff 15:67
strah* 8:74
strahl 8:62
strahlen 8:65
strai* 5:23 9:27 32:28
straight 5:53
straighten 9:38 32:37
stran* 10:64 32:21
strand 10:61 32:24
stranden 10:62
strat* 31:64
strategie 31:64
straß* 32:77
straße 32:60
straßenrand 32:62
straßenverkehr 32:62
strea* 23:84
stream 23:66
streaming 23:83
strec* 27:80
strecke 27:80
stree* 18:56 32:24
street 18:56 32:24
strei* 16:50
streifen 8:36 23:36
streiten 16:71
streitszene 16:65
stret* 15:74
stretch 15:74
strid* 27:56
stride 27:56
strin* 32:62
string 32:62
stron* 10:75
strong 10:68
stronger 10:62
strop* 3:84
strophe 3:81
strophen 3:67
struk* 2:68
strukturiere 2:68
strän* 10:65
strände 10:65
ström* 10:82
strömung 10:82
stubb* 32:61
stubborn 32:61
stuck 15:61
stude* 2:37 17:35
student 17:60
students 2:63
studi* 2:20 13:21 18:41
studio 13:27 18:53
studium 2:62
study 2:42 32:40
study* 2:62
studying 2:62
stuhl 30:58
stuhl* 30:62
stuhlbein 30:62
stumm* 20:61
stummfilm 20:61
stund* 2:18 7:19 19:41
stunde 2:52
stunden 19:74
stundenlangem 7:58
stunt* 22:74
stuntman 22:62
stuntseile 22:67
sturm 14:78
style 20:69
städt* 23:66
städte 23:66
ständ* 2:37 9:40
ständig 9:70
ständigen 2:63
stärk* 8:36 13:37
stärker 8:36 13:37
störe* 6:20 12:21 13:19 22:19
störend 6:57
störende 22:59
störenden 13:58
störendes 12:66
störg* 12:63
störgeräusche 12:63
stück 27:64
subje* 5:30 13:42
subject 5:23 13:48
subjects 5:57
subma* 32:51
submarines 32:51
submi* 23:82
submission 23:71
submissions 23:67
submit 23:62
subst* 29:65
substantiv 29:65
sudde* 14:72
sudden 14:72
suffi* 29:64
suffix 29:64
sugar 7:68
suit 27:38 28:39
suitc* 32:62
suitcases 32:62
suits 5:20 11:20 25:21 32:20
summi* 28:82
summit 28:82
sun 8:79
sunke* 7:65
sunken 7:65
sunli* 8:64
sunlight 8:64
sunny 14:64
sunri* 14:61
sunrise 14:61
sunse* 28:34
sunset 28:34
sunsh* 5:27 14:53
sunshine 5:27 14:53
suppe 26:72
suppl* 20:60
supply 20:60
suppo* 11:27 17:24 24:24
supporting 17:57
supports 24:58
supposed 11:66
surf 10:61
surfa* 11:21 30:39 32:22
surface 11:21 30:39 32:22
surfe* 10:64
surfers 10:64
surpr* 4:77
surprise 4:67
surprising 4:66
survi* 0:51 10:27
survive 0:51 10:27
suspe* 4:78
suspense 4:78
susta* 3:52
sustain 3:52
swap 22:34 32:32
sweet 32:62
swimm* 32:65
swimming 32:65
swing 3:25 21:23 32:28
sylla* 2:66
syllabus 2:66
symbo* 25:78
symbole 25:78
sync 6:62
synch* 6:40 12:32
synchron 6:59
synchronise 12:52
synco* 3:62
syncopation 3:62
synta* 24:84
syntax 24:82
syntaxfehler 24:64
syste* 32:62
system 32:62
szene 4:38 16:19
szene* 6:20 16:21 19:39
szenen 19:72
szenenprobe 16:64
szenenwechsel 6:64
säen 0:57
säge 30:83
sägen 30:78
sämig 26:66
sätze* 12:66
sätzen 12:66
säume* 15:63
säumen 15:63
table 30:51 32:24
table* 30:64
tabletop 30:64
tag 32:27
tage 19:23 20:26 32:25
tages* 19:47
tagesdisposition 19:52
tageskarte 1:59
tageslicht 13:36 19:38
tagesplan 19:62
taill* 15:62
taille 15:62
tailo* 15:75
tailor 15:66
tailoring 15:62
takes 6:24 16:26 20:26
takin* 21:61
taking 21:61
takt 3:74
takte 19:62
takte* 3:58
takten 3:58
tal 14:24 28:59
talen* 17:84
talent 17:83
talentsuche 17:64
talk 32:61
tangl* 15:60
tangling 15:60
tank 32:62
tape 17:70
tapes 17:73
tasse 11:84
taste 26:65
taste* 26:56
tastes 26:56
tausc* 6:27 9:27 32:26
tausche 9:67
tauschen 6:38 32:34
tax 32:68
teach 32:59
team 18:25 19:49
tear 15:67
teig 7:83
teigm* 7:62
teigmenge 7:62
teigr* 7:67
teigruhe 7:67
teile 0:18 32:30
teles* 8:62 32:25
telescope 8:43 32:38
teleskop 8:74
tell 7:20 29:41 32:21
tells 19:54
tempe* 14:69
temperatur 14:76
temperature 11:20 14:59
tempo 3:57 21:19
ten 20:25 27:49
tense 29:80
tense* 29:53
tenses 29:53
tensi* 3:34 4:36
tensing 3:57
tension 4:62
teppi* 32:70
teppich 32:56
teppichrand 32:63
termi* 19:61 32:20
termin 32:56
termine 19:78
test 2:75
teste 17:34 24:37
teste* 32:51
testen 32:51
testi* 2:37 32:33
testing 2:37 32:33
tests 24:72
tetra* 32:67
tetraeder 32:67
text 16:32 25:50
textb* 2:56
textbook 2:56
texte* 29:64
texten 29:64
textu* 22:77
texturen 22:66
textures 22:68
than 12:24 13:25 29:26
thank 17:64
theat* 23:86
theater 23:69
theaters 23:75
theatres 23:66
theatrical 23:83
there 1:28 28:24 32:25
therm* 32:68
thermometer 32:58
thermos 32:57
thick 11:36 30:37
thick* 26:79
thicken 26:79
thing* 29:55
things 29:55
threa* 15:74
thread 15:82
threads 15:57
threatened 31:64
three 2:24 6:23 23:26
thrif* 32:62
thrift 32:62
thron 32:62
thund* 14:76
thunder 14:68
thunderstorm 14:70
ticke* 1:71
ticket 1:80
tickets 1:56
ticketschalter 23:62
tidal 10:65
tide 10:81
tides 10:70
tief 0:37 30:38
tiefe 30:63
tiefe* 3:35 22:36
tiefenkarte 22:62
tiefer 3:59
tiera* 32:58
tierarzt 32:58
tight* 15:62
tighter 15:62
timel* 6:78
timeline 6:78
times 19:61
times* 19:65
timeslot 19:65
timet* 1:27 19:52
timetable 1:27 19:52
timin* 3:25 19:26 21:27
timing 3:25 19:26 21:27
tin 32:58
tips 0:61
tire 9:68
tisch 22:27 30:28 32:24
tisch* 30:81
tisches 30:56
tischler 30:62
tischplatte 30:78
title 25:67
toget* 17:19 32:55
together 17:19 32:55
toler* 0:63
tolerate 0:63
tomat* 0:61 26:24
tomaten 0:69
tomatenpflanzen 0:53
tomato 0:27 26:56
tomatoes 0:69
tomor* 14:39 32:38
tomorrow 14:39 32:38
ton 11:83
tonar* 3:71
tonart 3:71
tonau* 12:51 32:26
tonaufnahme 12:36 32:36
tonaufnahmen 12:59
toner* 11:62
tonerde 11:62
tonfo* 3:62
tonfolge 3:62
tonhö* 3:66
tonhöhe 3:66
tonig* 8:20 14:38 26:22
tonight 8:20 14:38 26:22
tonle* 3:69
tonleiter 3:69
tonsp* 6:37 12:38
tonspur 6:37 12:38
tools 30:73
top 7:39 21:19 32:19
topf 26:67
topfp* 0:65
topfpflanzen 0:65
touch 32:58
tour 28:34 32:37
track 6:21 12:21 22:20 32:21
track* 22:63
tracking 5:25 22:47
trackingmaske 22:62
trackingpunkte 22:62
trage 19:65
trage* 20:75
tragen 20:75
trail 28:76
trail* 28:75
trails 28:75
train 1:39 32:43
train* 27:74
trainiere 27:68
training 27:71
trans* 6:43
transfer 1:71
transition 6:80
transitions 6:76
translate 29:63
translation 29:62
transplant 0:71
transportiere 32:51
trave* 8:76
travel 8:76
trees 5:59
treff* 3:34 17:35
treffe 3:58
treffen 17:60
trekk* 28:77
trekking 28:77
trenn* 13:50
trenne 13:50
trepp* 12:62
treppenhaus 12:62
trete* 9:65
treten 9:65
trick* 22:36 29:36
tricktechnik 22:62
tricky 29:61
triff* 3:58
trifft 3:58
trim 6:73
trimm* 6:81
trimmen 6:74
trimming 6:76
tripo* 5:68
tripod 5:68
tritt 9:65
trock* 11:55
trocken 0:36 14:35
trockenen 10:59
trocknen 11:84
tropf* 32:71
tropfsteine 32:71
trotz 0:21 1:21 7:20 32:19
trous* 15:40 20:20 32:22
trousers 15:40 20:20 32:22
trug 20:58
truth 4:64
trägt 20:62
tube 9:72
tulpe* 0:61
tulpenzwiebeln 0:61
tun 0:34 9:36
tune 3:84
tungs* 13:58
tungsten 13:58
tunne* 32:57
tunnel 32:57
turm 31:85
turme* 31:57
turmendspiel 31:57
turne* 14:56
turned 14:56
turni* 26:63
turning 26:63
turtl* 10:64
turtles 10:64
tuxed* 20:65
tuxedo 20:65
tween 21:67
tween* 21:64
tweening 21:64
twelv* 21:59
twelve 21:59
twice 24:33
twink* 8:56
twinkling 8:56
twins 17:60
twist 4:82
typef* 25:76
typeface 25:76
types 24:58
typfe* 24:68
typfehler 24:68
typog* 25:79
typografie 25:72
typography 25:68
tyre 9:75
tägli* 10:59
täglich 10:59
täter 4:61
töne 3:70
töpfe* 11:84
töpfer 11:66
töpferei 11:59
töpfern 11:77
töpferscheibe 11:65
töpferware 11:62
türkl* 32:59
türklinke 32:59
türme* 31:54
türmen 31:54
türsp* 32:60
türspion 32:60
umbau 19:71
umbau* 19:59
umbauten 19:59
umbre* 14:71
umbrella 14:71
umfan* 32:65
umfang 32:65
umkeh* 28:67
umkehren 28:67
umkle* 20:67
umkleide 20:67
umlau* 8:78
umlaufbahn 8:78
umste* 1:77
umsteigen 1:77
umsti* 1:72
umstieg 1:72
umtop* 0:71
umtopfen 0:71
umwan* 31:57
umwandeln 31:57
umzie* 20:63
umziehen 20:63
umzug 32:55
under 9:25 13:27 32:25
under* 10:57
underwater 10:57
undon* 15:66
undone 15:66
unebe* 11:63
uneben 11:63
unend* 32:63
unendlichkeitszeichen 32:63
unerw* 22:65
unerwünschte 22:65
uneve* 25:60
uneven 25:60
unexp* 24:66
unexpected 24:66
unit 24:66
unive* 2:41 8:41
universe 8:65
university 2:75
universum 8:65
unnat* 16:34 21:35
unnatural 16:56
unnatürlich 21:54
unrav* 15:69
unravel 15:69
unrea* 24:66
unreachable 24:66
unreg* 29:73
unregelmäßige 29:73
uns 18:70
unsch* 5:76
unscharf 5:76
unser* 0:26 18:26 23:27
unserem 18:35 23:37
unseren 0:61
untan* 32:62
untangle 32:62
unten 15:32 25:35
unteren 0:65
unterfaden 15:71
unterlagen 32:62
unterricht 2:36 32:37
unterscheide 29:62
unterscheiden 20:36 32:38
unterscheidet 32:62
unterschied 29:36 32:36
unterwegs 28:78
unwan* 6:38 22:33
unwanted 6:38 22:33
unwra* 32:65
unwrap 32:65
unübe* 25:53
unübersichtlich 25:53
upbea* 3:62
upbeat 3:62
upcom* 2:69
upcoming 2:69
updat* 14:37 19:34
update 14:37 19:34
uphil* 9:49
uphill 9:49
uprig* 32:54
upright 32:54
upsta* 1:60
upstairs 1:60
upstr* 28:66
upstream 28:66
usabi* 25:65
usability 25:65
usefu* 2:51
useful 2:51
usher* 32:60
ushers 32:60
usual* 23:35 32:36
usually 23:35 32:36
vacuu* 32:56
vacuum 32:56
valid 1:73
valle* 14:36 28:49
valley 14:36 28:49
value 24:61
value* 24:63
values 24:63
van 32:53
varia* 24:79
variable 24:66
variablen 24:59
variables 24:67
varni* 30:59
varnish 30:59
vary 10:62
vase 11:79
vater 20:59
veget* 26:72
vegetable 26:64
vegetables 26:69
vendi* 32:63
vending 32:63
venue 18:66
venue* 23:67
venues 23:67
venus 8:58
verb 29:82
verbe* 29:75
verben 29:83
verbessere 27:39 29:38
verbi* 32:50
verbinde 32:77
verbinden 6:36 30:40
verbindung 1:65
verbs 29:81
verde* 8:38 15:37
verdeckt 8:66
verdeckten 15:64
verdo* 7:62
verdoppelt 7:62
verdü* 26:56
verdünnen 26:56
verfo* 18:60
verfolgungsszene 18:60
verfä* 0:37 32:34
verfärben 0:63
verfärbt 32:58
verfü* 18:36 19:36
verfügbar 18:62
verfügbarkeit 19:62
verga* 4:36 29:34
vergangenheit 4:36 29:34
verge* 2:81
vergesse 2:63
vergessen 2:79
vergl* 8:38 17:36
vergleich 17:61
verglühen 8:65
vergr* 8:65
vergrößerung 8:65
verha* 23:62
verhandelt 23:62
verhindert 15:65
verka* 23:81
verkaufen 23:81
verkl* 32:63
verklemmte 32:63
verkr* 3:59
verkrampft 3:59
verla* 18:38 23:38
verlangen 23:65
verlassen 18:66
verle* 23:73
verleih 23:82
verleihen 23:65
verleime 30:57
verli* 9:36 27:36
verliere 27:56
verliert 9:62
verlo* 32:66
verlorene 32:55
verlorenen 32:57
verme* 13:25
vermeiden 2:37 13:38
vermi* 16:54 18:27
vermieter 18:67
vermittelt 16:62
vermittle 16:70
verpa* 1:65
verpassen 1:71
verpasstem 1:61
verpasster 1:66
verpatzte 2:61
verra* 4:51 5:24
verrat 4:63
verrate 4:61
verrauscht 5:56
versa* 26:52 32:27
versalzen 26:60
versalzene 26:66
versand 32:64
verschachtelten 24:62
verschiebe 6:37 19:36
verschieben 6:41 19:39
verschiedenen 32:62
verschlossen 32:62
verschlusszeit 5:70
verschwinden 22:72
verschwindet 10:59
verschwommen 5:76
verse 3:80
versp* 1:80
verspätet 1:62
verspätete 1:60
verspätung 1:76
verst* 10:27 12:25 29:25
verstecken 10:66
verstehe 29:60
verständlich 12:59
versu* 16:57
versuch 16:57
verte* 2:21 19:20 31:20 32:21
verteidige 31:64
verteile 19:37 32:36
verteilen 2:68
vertr* 0:40 23:40
vertragen 0:62
vertrieb 23:67
vertriebswege 23:57
vertrocknet 0:64
verwa* 5:77
verwackeln 5:62
verwackelt 5:72
verwackelte 5:53
verwe* 29:51
verwechseln 29:63
verwende 29:78
verwenden 24:64
verwerten 26:65
verwi* 5:58
verwischt 5:58
verzi* 11:80
verzieht 11:80
verän* 5:26 10:55
verändere 5:62
verändern 10:78
veröf* 23:77
veröffentlichung 23:77
vesse* 11:66
vessel 11:66
vfx 22:72
video 6:67
video* 6:73
videos 6:68
videospuren 6:58
viele* 17:67
vielen 17:67
vier 1:37 3:35
viewp* 28:65
viewpoint 28:65
villa* 4:69
villain 4:69
visib* 6:26 8:42
visibility 14:61
visible 6:31 8:49
visit 18:77
visit* 25:76
visitenkarte 25:55
visitors 25:74
visua* 22:51 25:25
visual 22:51 25:25
visue* 22:51 25:25
visuell 22:38 25:35
visuellen 22:59
vita 17:62
vocab* 29:48
vocabulary 29:48
vocal 12:66
vocal* 12:67
vocals 12:67
voice 12:81
voice* 4:35 12:35
voices 4:35 12:35
vokab* 2:30 29:50
vokabeln 2:30 29:50
volum* 12:66
volume 12:66
vorau* 14:64
voraus 14:64
vorbe* 2:36 4:38
vorbereiten 2:36 4:38
vorde* 5:50 9:26
vordergrund 5:70
vorderrad 9:64
vorfü* 23:83
vorführen 23:65
vorführung 23:81
vorge* 4:60
vorgeschichte 4:60
vorhe* 4:26 14:50
vorhersage 14:70
vorhersehbar 4:63
vorle* 2:81
vorlesung 2:81
vorpr* 23:54
vorprogramm 23:54
vorsc* 6:57
vorschau 6:57
vorsp* 17:84
vorspiel 17:64
vorsprechen 17:83
vorst* 23:62
vorstellungen 23:62
vorta* 26:65
vortag 26:65
vorve* 23:62
vorverkauf 23:62
vorzi* 19:62
vorziehen 19:62
vowel* 29:59
vowels 29:59
wachs 32:51
wachs* 32:67
wachsmalstifte 32:67
wacke* 9:27 30:50
wackelt 9:27 30:50
wagen 1:75
wagen* 1:65
wagenplan 1:65
waggo* 1:64
waggon 1:64
wahls* 32:62
wahlsystem 32:62
waist 15:73
wald 18:61
wale 10:62
walk 21:81
walki* 14:24 21:26 27:24
walking 14:24 21:26 27:24
wall 13:38 22:19 32:21
wand 5:19 11:19 13:41
wande* 28:67 32:20
wanderer 28:55
wandern 28:53 32:23
wanderrucksack 28:48
wanderschuhe 28:73
wanderstiefel 28:63
wanderstöcke 28:66
wanderung 28:43 32:41
wanderweg 28:75
wanderwege 28:72
wange 13:62
wange* 13:59
wangen 13:59
wardr* 20:71
wardrobe 20:71
wareh* 18:77
warehouse 18:77
warmu* 27:62
warmup 27:62
wasch* 15:52 32:26
waschen 15:74
waschmittel 32:62
wash 13:36 15:35
washe* 13:55
washed 13:55
washi* 10:64
washing 10:64
wasse* 10:50
wasser 10:62
wasserfall 22:63
wasserkocher 32:62
wasserstand 10:64
wasserzeichen 32:64
water 0:24 32:23
water* 0:42 14:25
watering 0:79
waterproof 14:65
watery 26:69
watt 10:64
wavef* 12:62
waveform 12:62
waves 10:83
wax 32:62
way 8:34 27:37
wear 20:62
weath* 14:55 32:25
weather 14:55 32:25
webde* 25:60
webdesign 25:60
webpa* 25:60
webpage 25:60
webse* 25:64
webseite 25:64
websi* 25:66
website 25:66
wechs* 1:22 9:21
wechsel 6:65
wechselhaft 14:66
wechseln 0:26 1:26 9:25
wechselt 1:65
wechsle 9:37 32:39
week 0:38 18:35
weeke* 14:26 32:50
weekend 14:26 32:50
weg 6:27 13:27 28:28
wege 28:72
weges* 28:59
wegesrand 28:59
wegsc* 6:58
wegschneiden 6:58
weibl* 29:63
weiblich 29:63
weich 13:25 21:26 26:27
weich* 13:77
weiche 13:60
weicher 13:64
weichlicht 13:62
weigh* 21:70
weightless 21:70
weit 8:33 10:37
weite* 1:28 17:28
weitere 17:73
weiteren 19:60
weiterfahrt 1:66
weiterreisen 1:61
weitesten 10:61
weitw* 5:73
weitwinkel 5:69
weitwinkelobjektiv 5:56
weiß 25:61
weiße 13:60
weißr* 25:55
weißraum 25:55
welk 0:64
welke* 0:60
welken 0:60
well 4:33 31:37
welle* 10:59 32:19
wellen 10:59 32:19
wellt 15:65
welta* 8:76
weltall 8:76
weltw* 23:61
weltweit 23:61
wen 18:38 32:37
wende 18:38 32:37
wende* 4:53 32:25
wendeltreppe 32:56
wendepunkt 4:74
wendu* 4:81
wendung 4:81
wenig 5:49 7:28
wenig* 15:36 27:37
wenigen 15:36 27:37
werkb* 30:64 32:19
werkbank 30:64 32:19
werks* 30:38 32:32
werkseinstellungen 32:53
werkstück 30:66
werkz* 30:65
werkzeug 30:65
wert 24:67
wespe* 32:59
wespen 32:59
west 1:58
""",
"""
wet 7:27 14:50
wette* 14:52 32:30
wetter 14:21 32:56
wetterbericht 14:75
wettervorhersage 14:61
wettk* 27:75
wettkampf 27:75
whale* 10:64
whales 10:64
wheel 9:43 11:43
wheel* 9:39 32:35
wheelchair 32:59
wheels 9:68
wheth* 18:35 29:36
whether 18:35 29:36
whisk 7:38 26:36
white 10:34 13:35
whole 2:60
wicht* 32:51
wichtiger 32:51
widea* 5:65
wideangle 5:65
wider 5:39 23:40
wides* 8:65
widest 8:65
wieder 30:35
wiederholen 2:73
wiederholung 21:65
wiederlesen 2:63
wig 20:62
wilt 0:57
wilti* 0:75
wilting 0:75
win 31:66
wind 14:76
windg* 12:68
windgeräusche 12:68
windi* 14:64
windig 14:64
windo* 1:23 24:24
window 1:32 23:18 24:33
windows 32:62
windowsill 0:59
winte* 27:36 32:36
winter 32:62
winterpause 27:62
wipe 30:58
wire 22:68
wires 22:67
wirke* 16:33 20:39
wirken 16:33 20:39
wobbl* 9:48 30:29
wobble 9:60 32:20
wobbling 9:71
wobbly 30:78
woche 27:37 32:33
woche* 14:76
wochenende 14:76
wolke* 14:70
wolken 14:79
wolkenbänder 8:64
wolkenstreifen 14:62
wolle 15:62
womit 26:64
wood 30:77
woode* 30:81
wooden 30:81
woodw* 30:59 32:21
woodworking 30:59 32:21
wool 15:62
woran 7:20 14:41 24:20
worau* 17:21 18:21 32:40
worauf 17:38 18:37
woraus 32:73
word 12:19 29:61
words 12:48 29:33
workb* 30:76
workbench 30:76
worko* 27:71
workout 27:71
works 15:49
works* 32:70
workshop 32:70
worms 0:65
worn 20:74
wort 29:32 32:49
worte 16:62
wortf* 29:65
wortformen 29:65
worth 2:62
worts* 29:67
wortstellung 29:67
wrap 19:48 32:25
write 3:37 24:39
write* 4:55
writes 4:55
writi* 4:61
writing 4:61
wurze* 0:72
wurzeln 0:72
wut 16:71
wächs* 0:55
wächst 0:55
wähle 5:26 13:25 17:25
währe* 16:76
während 16:76
wörte* 24:26 29:52
wörter 29:73
wörterbuch 24:64
würfe* 32:62
würfel 32:62
würze 26:75
würze* 26:76
würzen 26:76
yarn 15:69
year 32:57
years 20:59
yeast 7:83
yello* 0:75
yellow 0:75
yeste* 26:58
yesterday 26:58
york 1:65
young* 17:62
younger 17:62
zahle* 32:60
zahlenschloss 32:60
zehn 1:28 2:24 4:24
zeich* 21:79
zeichentrick 21:62
zeichentrickfigur 21:58
zeichnung 21:65
zeichnungen 21:61
zeige 4:65
zeige* 16:52 23:28
zeigen 16:52 23:28
zeigt 8:38 24:39
zeitb* 19:62
zeitbedarf 19:62
zeitf* 19:26 29:51
zeitfenster 19:62
zeitform 29:66
zeitformen 29:56
zeitl* 6:52 21:24
zeitleiste 6:52 21:24
zeitp* 19:79
zeitplan 19:79
zeits* 4:63
zeitsprung 4:63
zenti* 15:59
zentimetern 15:59
ziege* 32:67
ziegel 32:67
ziehe 9:61
ziehe* 31:76
ziehen 31:76
zieht 10:42 20:20
ziel 4:21 27:57
zielg* 25:57
zielgruppe 25:57
zimme* 0:82
zimmerpflanze 0:82
zinc 32:58
zippe* 15:70
zipper 15:70
zisch* 12:59
zischt 12:59
zoom 5:80
zoome* 5:62
zoomen 5:62
zoomi* 5:62
zooming 5:62
zuber* 26:64
zubereiten 26:64
zucke* 7:68
zucker 7:68
zuein* 32:54
zueinander 32:54
zufah* 18:71
zufahrt 18:71
zug 1:53 32:27
zugan* 18:77
zugang 18:77
zugau* 1:63
zugausfall 1:63
zugfa* 1:64
zugfahrt 1:64
zurüc* 10:54
zurück 10:48
zurückweichen 10:60
zusammen 7:19 32:28
zusammenfallen 7:67
zusammenfassung 2:63
zusammenfügen 6:64
zusammenspielen 3:59
zusch* 23:43 30:22
zuschauer 23:66
zuschneiden 15:26 30:55
zusät* 19:65
zusätzliche 19:65
zutat* 26:75
zutaten 26:75
zuver* 14:36 32:33
zuverlässig 14:61
zuverlässigen 32:55
zuzuh* 16:64
zuzuhören 16:64
zwanz* 27:55
zwanzig 27:55
zweig* 28:61
zweigt 28:61
zweim* 10:48
zweimal 10:48
zweit* 17:29 20:26
zweite 17:36 29:37
zweiten 16:19 17:22 20:38
zwieb* 26:74
zwiebeln 26:74
zwisc* 2:40 21:40
zwischenbilder 21:67
zwischenpose 21:57
zwischenprüfung 2:72
zählt 2:62
züge 31:68
ähnli* 29:63
ähnlich 29:63
älter 20:61
änder* 21:32 32:18
ändere 21:51 32:28
ändert 29:64
änderungsliste 20:57
ärmel 22:56
öffen* 23:54 32:26
öffentlich 23:67
öffentliche 23:64
öffentlichen 32:62
öffne* 24:35 32:36
öffnen 24:75
öffnet 18:20 32:59
ölen 9:67
übe 29:62
üben 2:35 3:31
überb* 6:69
überblendung 6:69
überg* 6:62 21:18
übergang 6:58 21:21
übergänge 6:56
überh* 18:58
überhaupt 18:58
überl* 10:65
überleben 10:65
übern* 28:82
übernachten 28:82
überr* 4:79
überraschend 4:63
überraschende 4:72
überraschenden 4:60
übers* 25:47
überschrift 25:77
übersetze 32:54
übersetzen 29:67
übersetzung 29:65
übersichtlich 25:67
übersichtlicher 25:62
übersichtliches 25:59
überspringt 24:67
überspült 10:63
übert* 16:33 32:35
übertragenen 32:60
übertriebene 16:57
überz* 17:60
überzeugendes 17:60
"""
        ]
        var table = [String:[(Int,Int)]]()
        for chunk in chunks {
            for line in chunk.split(separator: "\n") {
                let parts = line.split(separator: " ")
                table[String(parts[0])] = parts.dropFirst().map {
                    let p = $0.split(separator: ":")
                    return (Int(p[0])!,Int(p[1])!)
                }
            }
        }
        return table
    }()
    private static func semantic(_ words: Set<String>) -> Int? {
        guard (4...24).contains(words.count),
              words.isDisjoint(with: semanticBlock) else { return nil }
        var totals = Array(repeating: 0,count: 33)
        var support = Array(repeating: 0,count: 33)
        var groups = [String:[Int:Int]]()
        for w in words where w.count >= 3 && w.allSatisfy({ "abcdefghijklmnopqrstuvwxyzäöüß".contains($0) }) {
            let key = String(w.prefix(5))
            let exact = meaning[w]
            guard let entries = exact ?? (w.count >= 6 ? meaning[key+"*"] : nil) else { continue }
            for (i,x) in entries {
                let weight = exact == nil ? x*4/5 : x
                let prior = groups[key]?[i] ?? 0
                groups[key,default: [:]][i] = max(weight,prior)
            }
        }
        for g in groups.values {
            for (i,x) in g { totals[i] += x; if x >= 31 { support[i] += 1 } }
        }
        guard let i = totals.indices.max(by: { totals[$0] < totals[$1] }), i < 32,
              support[i] >= 3, totals[i] >= 95, totals[32] < 45,
              totals.indices.allSatisfy({ $0 == i || totals[i] >= 2*totals[$0] + 20 }) else { return nil }
        return i
    }
    private static let semanticBlock = Set("and und both plus sowie or oder versus between zwischen nicht not never kein keine statt instead verlängere kürze ändere erweitere verschiebe verwende extend shorten adjust sie es ihn ihnen ihm er it them they that those about wenn falls".components(separatedBy: " "))
    private static func candidate(_ text: String) -> Evidence {
        guard text.utf8.count <= 384, !text.utf8.contains(0) else { return Evidence() }
        switch link(text) {
        case .none: break
        default: return Evidence()
        }
        var line = text.lowercased().precomposedStringWithCanonicalMapping
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !line.contains(where: { "#„“\"".contains($0) }) else { return Evidence() }
        let question = line.contains("?")
        while let last = line.last, "!?.".contains(last) { line.removeLast() }
        if line.contains("?") { return Evidence(conflict: true) }
        let words = Set(line.split { !$0.isLetter }.map(String.init))
        if otherSenses.contains(where: { $0.isSubset(of: words) }) { return Evidence(conflict: true) }
        let joined = domains.contains { !words.isDisjoint(with: $0.strong) } && !words.isDisjoint(with: ["und","and","or","oder","versus","between","zwischen"])
        var best = 0, second = 0
        var winner: [Double]?
        for domain in domains {
            let pair = domain.pairs.contains { $0.isSubset(of: words) }
            let strong = words.intersection(domain.strong).count
            let weak = words.intersection(domain.weak)
            let competing = joined && !weak.isDisjoint(with: ["train","zug","running","audio"])
            let score = max(pair || competing ? 3 : 0, 3 * strong + weak.count)
            if score > best {
                second = best
                best = score
                winner = domain.vector
            } else { second = max(second, score) }
        }
        if second >= 3 || (best >= 3 && second >= best - 1) { return Evidence(conflict: true) }
        if !words.isDisjoint(with: excluded) { return Evidence() }
        if best < 3 && words.contains("zug") { return Evidence(conflict: true) }
        if question && words.count >= 3 && best >= 3 { return Evidence(winner) }
        if question, let index = covered(words) { return Evidence(domains[index].vector) }
        if let base = GodaiLocalEmbedding.encode(question ? line + "?" : text) {
            return Evidence(base)
        }
        guard question, words.count >= 4, words.isDisjoint(with: ["and","und","between","zwischen"]),
              let index = learnedClass(line) ?? infer(line.split(separator: " ").map(String.init), active: nil) ?? semantic(words) else { return Evidence() }
        return Evidence(domains[index].vector)
    }

    // Only the candidate selection sees a normalized suffix. Never rewrite a turn.
    private func selectForRepeatedEnding(_ text: String, _ vector: [Double],
                                         _ language: GodaiClarifier.Language) {
        var line = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let suffix = line.reversed().prefix { "!?.".contains($0) }
        guard suffix.count > 1, suffix.contains("?"), let active = topics.current,
              case .standard = GodaiRouter.route(text) else { return }
        line.removeLast(suffix.count)
        line += "?"
        let probe = GodaiTopics()
        defer { probe.close() }
        for name in topics.names.reversed() {
            guard case .switched = probe.begin("New topic: " + name, language: language) else { return }
            if let profile = profiles[name.lowercased()] {
                guard probe.setProfile(name, space: GodaiLocalEmbedding.space, vector: profile) else { return }
            }
        }
        let step = probe.beginSemantic(line, language: language, space: GodaiLocalEmbedding.space, vector: vector)
        guard case .dialogue(.ready(let work)) = step, case .standard = work.turn.decision,
              let name = probe.current, name != active else { return }
        _ = topics.begin("Back to " + name, language: language)
    }
    private static let followUps: Set<String> = [
        "wie lange dauert das", "wie lange dauert es", "wie lange noch", "wie oft",
        "und dann", "und danach", "wie geht es weiter", "warum", "wieso", "weshalb",
        "wie mache ich das", "wie funktioniert das", "wie verhindere ich das",
        "was brauche ich dafür", "was passiert dann", "geht das auch anders",
        "und wenn das nicht klappt", "kannst du das genauer erklären", "was meinst du damit",
        "how long does that take", "how long does it take", "how often", "and then", "what next",
        "what happens next", "why", "how do i do that", "how does that work", "how can i prevent that",
        "what do i need for that", "is there another way", "what if that fails", "what do you mean",
        "wie lange dauert so etwas", "wie viel zeit braucht das", "wie viel zeit muss ich dafür einplanen",
        "was mache ich danach", "was ist der nächste schritt", "was kommt danach", "woran liegt das",
        "wie kann ich das ändern", "wie kann ich das vermeiden", "was könnte ich stattdessen tun",
        "was bedeutet das", "gibt es dafür eine alternative", "geht das auch schneller",
        "how long will it take", "how long should that take", "how much time do i need for that",
        "what should i do next", "what comes after that", "what is the next step", "why is that",
        "how can i fix that", "how can i avoid that", "what does that mean", "can i do that faster",
        "is there an alternative", "what else can i try"
    ]
    private static let specific = try! NSRegularExpression(pattern: "^(und |and |also |so |bitte |please )?((kannst|könntest|würdest) du (mir )?(das|es)( mir)?( bitte)?( noch einmal| nochmal| genauer| einfacher| anders| kurz| schritt für schritt| anhand eines beispiels| an einem beispiel)? (erklären|zeigen|vormachen|beschreiben|zusammenfassen|verdeutlichen)|(kannst|könntest|würdest) du mir (dafür|dazu) (ein|noch ein|ein konkretes|ein anderes) beispiel (geben|zeigen|nennen)|(hast du|gibt es) (dazu|dafür) (noch )?(einen tipp|einen trick|eine alternative|ein beispiel|eine einfachere möglichkeit)|wie (kann|könnte|soll) ich (das|es)( selbst| am besten| einfach| schnell)? (testen|prüfen|überprüfen|vereinfachen|wiederholen|verbessern|vermeiden|erkennen|umsetzen)|wie lässt sich (das|es)( am besten| einfach)? (testen|prüfen|überprüfen|verbessern|vereinfachen|vermeiden)|(was|worauf) (muss|müsste|soll|sollte|kann) ich (dabei|dazu)( noch| besonders)? (beachten|achten|wissen)|wie oft (soll|sollte|kann|muss) ich (das|es) (machen|wiederholen|üben|prüfen)|was (wäre|ist) (dabei|daran) (besonders |am meisten )?(wichtig|schwierig|problematisch)|wie viel (zeit|aufwand|arbeit) (steckt dahinter|brauche ich dafür|kostet das)|(würde|könnte) das( auch)? (alleine|schneller|einfacher|anders|ohne hilfe) (gehen|klappen|funktionieren)|(can|could|would) you (please )?(explain|show|summarize|simplify|clarify|repeat|demonstrate) (that|this|it)( to me)?( again| more simply| in detail| step by step| with an example| in simpler terms| another way)?|(can|could|would) you (give|show) me (an|another|a simple|a concrete|a practical) example (of|for) (that|this|it)|(can|could|would) you break (that|this|it) down( for me| into steps)?|how (can|could|should|do|would) i (check|verify|test|improve|simplify|avoid|repeat|fix|prevent|change|shorten) (this|that|it)( myself| safely| a little| quickly| on my own)?|how (often|long) (would|does|should|will) (it|this|that)( normally| usually| roughly)? (take|last|need repeating)|(is there|do you have) (a trick|an alternative|a shortcut|a simpler way|an example|another option) (to|for|of) (that|this|it)|what (makes|would make) (this|that|it)( so| more)? (hard|difficult|easier|better|different)|(is|would) (this|that|it) (worth the effort|hard to do on my own|possible without help|easy to repeat)|(can|could|should) i (do|try|repeat|test) (that|it|this) (another way|on my own|again|differently|myself)|what (if|happens if) i (leave|left|skip|skipped) (that|it|this)( out)?)( bitte| genau| please)?$")
    private enum Link { case none, previous, specific, cue(String) }
    private static func link(_ text: String) -> Link {
        guard text.utf8.count <= 112 else { return .none }
        var q = text.lowercased().precomposedStringWithCanonicalMapping
            .split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        while let last = q.last, ".!?".contains(last) { q.removeLast() }
        if specific.firstMatch(in: q, range: NSRange(q.startIndex..., in: q)) != nil { return .specific }
        for prefix in ["und ", "and ", "also ", "so ", "bitte ", "please "] where q.hasPrefix(prefix) {
            let tail = String(q.dropFirst(prefix.count))
            if followUps.contains(tail) { return .previous }
        }
        for suffix in [" ungefähr", " genau", " eigentlich", " normalerweise", " in etwa", " roughly", " exactly", " usually", " please"] where q.hasSuffix(suffix) {
            if followUps.contains(String(q.dropLast(suffix.count))) { return .previous }
        }
        if continuation.firstMatch(in: q, range: NSRange(q.startIndex..., in: q)) != nil || followUps.contains(q) { return .previous }
        for prefix in ["und die ", "und der ", "und das ", "und ", "was ist mit ", "and the ", "and ", "what about the ", "what about "] where q.hasPrefix(prefix) {
            let word = String(q.dropFirst(prefix.count))
            if word.count >= 3 && word.allSatisfy({ $0.isLetter }) { return .cue(word) }
        }
        return .none
    }

    // A single word is only evidence inside an established dialogue.
    private static let words: [String: Substring] = Dictionary(uniqueKeysWithValues:
        GodaiEmbeddingWeights.data.split(separator: "\n").map { line in
            let pair = line.split(separator: " ", maxSplits: 1)
            return (String(pair[0]), pair[1])
        })
    private static func contextWord(_ word: String) -> [Double]? {
        guard let row = words[word] else { return nil }
        let v = row.split(separator: " ").compactMap { Double($0) }
        let norm = similarity(v, v).squareRoot()
        guard v.count == GodaiLocalEmbedding.dimensions, norm > 0 else { return nil }
        return v.map { $0 / norm }
    }

    private static func similarity(_ a: [Double], _ b: [Double]) -> Double {
        zip(a,b).reduce(0.0) { $0 + $1.0 * $1.1 }
    }

    // No answer text is inspected. A fresh completed turn and a unique profile must agree.
    private var recentKey: String?
    private static let hints = """
samen setzlinge dünger kompost blüten seeds compost fertilizer leaves
anschluss anschlusszug fahrplan abfahrt umstieg trains platform delays
klausur stoff lerntempo lernplan lernkarten revision flashcards
akkord oktave tonleiter rhythmus taste akkorden chord octave rhythm
dialog szene protagonist spannung characters scenes dialogue
blendenöffnung belichtung fokus weitwinkel exposure lenses focal
clip zeitleiste spuren bildspur tonspuren schnittkante übergang transitions trimming
sauerteig mehl brotkruste krumen sourdough loaves proofing
sterne ringen ringe umlaufbahn mondlicht moons galaxies
reifen hinterrad vorderrad sattel gangschaltung tires pedals gears
strömung strömungen wasserstand küste currents tides coastline
henkel glasur brennofen schale glasuren glaze handles firing
gesang sprache stimme stimmen rauschen pegel singing speech record microphones vocals
reflektor reflektoren schattenwurf belichtung reflector highlights brightness
regenwolken schnee windböen temperatur snowfall thunderstorms
garn nähte fäden stiche nähfuß needles seams threads
proben inszenierung schauspielern proben rehearsals performances
bewerber besetzung hauptrolle applicants callbacks auditioning
drehgenehmigungen genehmigungen privatgelände permissions permits
drehbeginn drehschluss drehpause zeitplan breaks setups
kleider kleidung ersatzkostüm kostümwechsel outfits jackets
schlüsselbilder schlüsselbildern schritten figur blinzeln blinking poses
masken funken drähte raucheffekten sparks explosions smoke
kinos kinostarts vertrieb kinoverleih bookings screenings
schleifen fehler aufruf listen loops functions arguments
buchstaben schriftgröße zeilenabstand headline spacing lettering
zwiebeln salz gewürze suppen onions salt spices
ausdauer tempo laufstil strecke distances races stride
abstieg gipfeln hütten pfad paths descent climbs
zeiten zeitformen verben wortstellung unregelmäßigen verbs vocabulary
schleifpapier holzmaserung körnung säge sandpaper grit planks
springern turm bauern dame figuren könig pawns knights rooks
""".split(separator: "\n").map { Set($0.split(separator: " ").map(String.init)) }
    private static let fillers = Set("wie was kann könnte soll sollte muss ich man wir du den der die das dem ein einen eine einem einer des im in am an auf bei mit zum zur von aus für und auch dann dabei dazu damit diesen diesem diese dieser gleichen selben noch hier dort nun genau sich ändern gilt klappt funktioniert geht verlängere kürze ändere verbessern verwende nehme nutzen verwenden einstellen anpassen prüfen machen ist sind wäre wenn es how what can could should would do does i we you it this that these those for at on in from to of with the a an and both also then about same here there too again still work works use adjust extend shorten change try need improve check is are if".split(separator: " ").map(String.init))

private static let vocabulary = """
blattspitze blattspitzen blossoms blumenerde blätter blüten compost dünger düngung erde fertilizer feucht frost gardening garten gießen gießwasser gärtnern jungpflanze jungpflanzen keimling keimlinge keimlingen kompost leaves pflanzen pflanzenerde pot repotting roots samen sapling saplings schattig seedlings seeds setzling setzlinge setzlingen shade shallow soil stauden sämlinge topf umtopfen watering wilted wurzeln wässern
abfahrt abfahrten anschluss anschlusszug anschlusszüge anschlusszügen bahnfahrkarte bahnhof bahnsteig bahnsteige bahnsteigen boarding cancelled carriage commuter delays departure departures einstieg fahrkarte fahrkarten fahrplan fares gleis gleiswechsel haltestelle hauptbahnhof intercity nachtzug platform platforms railcard railway regionalbahn replacement reservation rückfahrt seat service sitzplatz station steige ticket timetable train trains transfers umsteigen umstieg verspätung zug zugfahrt zugverbindung zugverbindungen züge zügen
assignments blackout coursework exam examen exams flashcards grades klausur klausuren lecture lectures lernen lernkarte lernkarten lernplan lernpläne lernplänen lernstoff lerntempo lernzeit notes practice professor prüfung prüfungen prüfungsstoff prüfungsvorbereitung quizzes recall review revision semester stoff studiengang studying syllabus timetable timetables vorlesung
akkord akkorde akkorden anschlag arpeggio arpeggios chord chords finger fingersatz fingersätze hand handgelenk hands harmonies keyboards keys klavier klaviertasten melodies melody metronome music musik notenlesen octave oktave oktaven pedal piano play rhythm rhythmus scales spielen tastatur taste tasten tempo tonleiter tonleitern trill wrist
angst antagonist arcs character characters charakter charaktere charakteren dialog dialoge dialogen dialogue drehbuch drehbuchautor drehbücher figuren handlung handlungsbogen hauptfigur motive plot protagonist protagonists reveal satz scene scenes screenplay scriptwriting spannung spannungsbogen storyline storylines subtext szene szenen villain
aperture apertures belichtung belichtungszeit blende blendenöffnung brennweite brennweiten camera distortion edge exposure exposures faces focal focus fokus frame hintergrund kamera kameralinse kameras lens lenses linse linsen objektiv objektive objektiven optics schärfe schärfentiefe shutter shutters stretched unscharf verschlusszeit weitwinkel zoom
bildschnitt bildspur bildspuren clip clips cut cutaway cuts editing film filmschnitt footage pacing reaction schneide schnitt schnitte schnittkante schnittprogramm schnittpunkte schnittpunkten schnittsoftware shot spuren timeline timelines tonspuren transition transitions trim trimming trims videoschnitt videospur videospuren zeitleiste zeitleisten überblendung überblendungen übergang übergänge übergängen
aufgehen backen backofen backzeit bake bread brot brotkruste brotteig cracking crust crusts dough flour fällt gärzeit hefe hefemenge hefeteig krumen kruste krusten loaves mehl oven proofing rise rising sauerteig sourdough starter starters teig teige teigen triebmittel yeast
astronomy constellations flackert galaxien galaxies horizon jupiter kreist mond monde monden mondfinsternis mondlicht moon moons orbit orbits planet planeten planets punkt red ringe ringen rings satellites saturn stars sternbilder sterne sternwarte telescope telescopes teleskop teleskope teleskopen umlaufbahn umlaufbahnen
berg bicycle bike brakes bremsen chain cycling derailleur fahrrad fahrradkette fahrradreifen gang gangschaltung gears gänge gängen handlebars hinterrad hinterreifen kette ketten pedal pedale pedals rear reifen ritzel räder rädern saddle saddles sattel schaltung springt tires treten tyres uphill vorderrad vorderreifen wheel wheels
beach beaches coastline currents ebbe flut gezeiten küste küsten küstenlinie meer meeresspiegel ocean pier sandbank sandstreifen seashore shore strand strandlinie strömung strömungen surf tide tides underwater verschwindet vollmond wasserstand wasserstände waves wellen
bowl bowls brennofen brennöfen ceramic clay cups drying firing glasiere glasieren glasur glasuren glaze glazes handles henkel keramik keramikschalen kiln kilns potter pottery rand reißt rim schale ton tonmasse trocknen trocknung töpfern töpferscheibe vase vasen wheel wobbling
audio aufnahmen brummen geräusche gesang hear hiss höre kopfhörer lautstärke leisen levels microphone microphones mics mikro mikrofon mikrofone mikrofonen mikros nachhall noise passagen pegel pop rauschen record recording recordings singing sound speech sprachaufnahme sprache stimme stimmen störgeräusche tonaufnahme tonaufnahmen tonspur vocals voice voices whispers
ausleuchtung backlight belichtung brightness cheek darker diffuse diffusers gesicht hart highlights lampen lamps leuchten licht lichtquelle lichtquellen lichtsetzung light lighting lights nase reflections reflector reflektor reflektoren schatten schattenwurf scheinwerfer schlagschatten set shadow shadows softbox
böen clouds forecast forecasts frost gewitter gewitterwolken luftdruck nass niederschlag overnight rain regen regenfälle regenfällen regenwolken schnee showers snowfall storm storms sturm temperatur temperaturen temperatures thunderstorm thunderstorms unwetter weather wetter wetterbericht wind windböen winds windstärke wolken
fabric fabrics faden fäden garment garn hem hems jeansstoff nadel nadeln naht needle needles nähen nähfuß nähmaschine nähmaschinen nähnadeln nähte nähten saum seams sew sewing stich stiche stichen stitch stitches stoff stoffe thread threads underneath
actors bewegen darsteller darstellern directing direction director inszenieren inszenierung inszenierungen natürlicher performance performances proben quieter regie regieanweisung regieanweisungen rehearsal rehearsals scene schauspieler schauspielern stage staging szene szenenproben take wirkung
actor applicants audition auditioning auditions auswahl besetze besetzung bewerber bewerbern callback callbacks cast casting castingrunde castings einladen hauptrolle hauptrollen kandidaten lead nebenrolle nebenrollen role roles rolle rollen runde tape twins vorsprechen
aufnahmen building crew drehgenehmigung drehgenehmigungen drehkulisse drehort drehorte drehorten drehplätze drehplätzen erlaubnis erlaubt factory filming genehmigung genehmigungen inside locations motivsuche owner permissions permits privatgelände schwimmbad scout scouting venues verlassenen
aufnahmeleitung breaks call callsheet day disposition dispositionen drehbeginn drehpause drehplan drehpläne drehplänen drehschluss drehtag drehtage drehtagen drehzeiten einstellungen mittagspause schaffen schedule schedules scheduling setups shooting szenen take time times tonight wrap zeitplan zeitpläne
anprobe anproben changes continuity costume costumes ersatzkostüm fittings garderobe hauptfigur hero jacket jackets kleider kleidung kleidungsstücke kleidungsstücken kostüm kostüme kostümen kostümwechsel mantel outfit outfits schmutzig spare szene wardrobe wardrobes
ablauf animate animation animieren animiert animierte ball bewegung bewegungen blinking blinzeln bouncing cycle cycles einzelbilder einzelbildern figur frames hüpfende inbetweens jump keyframe keyframes landen movements posen poses schlüsselbilder schlüsselbildern schritten steif walk
chromakey composited compositing debris drähte edges effects effekte effekten erase explosions funken funkeneffekte greenscreen greenscreens grüne haaren kanten leuchten masken masks particles post rauch raucheffekten rauchpartikel simulate simulation simulationen simulations simuliere smoke sparks trackingpunkte vfx wires
auswertung book bookings bringen cinemas distribution distributors feature film filmstart filmverleih kino kinos kinostart kinostarts kinoverleih kinovorstellungen premiere programmkinos release releases screenings streifen theaters theatrical verleih verleihfirmen vertrieb vorstellungen
argument arguments aufruf code coding compiler crash debug debugger errors exceptions fehler fehlermeldungen functions funktion funktionen funktionsaufruf ide leeren liste listen loop loops methoden methodenaufruf methods parameter parameters program programmers programmieren programmierung programming quellcode quelltext schleife schleifen stürzt
brand buchstaben colors colours design farbe farben farbpalette farbpaletten font fonts headings headline layout lesbar lettering logo logos palettes plakat poster schrift schriftart schriftarten schriften schriftgröße schriftgrößen spacing typefaces typografie typography whitespace zeilenabstand zeilenabstände überschrift überschriften
cook cooking gemüse gewürze gewürzen ingredients kochen kochtopf kürbissuppe lentils onions pan pfanne retten salt salz sauce saucen sauces seasonings servieren soup soups soße soßen spices sticking suppe suppen vegetables versalzene würzen zutaten zwiebeln
anstiege anstiegen ausdauer distances faster finish geschwindigkeit geschwindigkeiten hills jogging kilometer kondition langsamer laufen laufgeschwindigkeit laufschuhe laufstil laufstrecke laufstrecken lauftraining letzten läufer marathon pace pacing race races run runners running speed strecke stride strides tempo
abstieg abstiege abstiegen aufstieg aufstiege aufstiegen berge berghütten boots climb climbs descent descents gipfel gipfelkreuz gipfeln hikes hiking hills hütte hütten paths pfad ridge rocky strecken summit summits trail trails wanderpfade wanderung wanderungen wanderwege
conjugation conversation grammar grammatik grammatikregeln konjugieren language languages nebensatz past perfect perfekt satz satzbau sentences spanish sprache sätze sätzen tense tenses unregelmäßigen verb verben verbs vocabulary vokabeln wortstellung zeiten zeitform zeitformen
boards brett bretter brettern gesägten grain grit hobel holz holzbrett holzbretter holzmaserung körnung körnungen lumber maserung oak plane planks sand sandpaper sawdust saws schleifpapier schleifpapiere sperrholz splitter staining säge sägen tischlerei werkbank werkbänke werkzeuge werkzeugen woodworking workbenches
bauern bishops board brett checkmate chess dame damen figuren fork king kings knight knights könig könige königen pawn pawns pieces queen queens rochieren rooks schach schachbrett schachfigur schachfiguren schachgebot schachspiel schachzug schachzüge schachzügen springer springern turm türme türmen
""".split(separator: "\n").map { Set($0.split(separator: " ").map(String.init)) }
    private static let phrase = try! NSRegularExpression(pattern: "^((und |also |okay |ok |sag mal |naja |na )?(wie (sieht es|steht es|ist es|ist das|wärs|wäre es) (denn |eigentlich )?(bei|mit|für)|was (ist|wäre|mach ich|mache ich) (denn |eigentlich )?(bei|mit|für)|gilt (das|es)|klappt das|geht das|funktioniert das|wie geht das) (auch |dann |denn )?(bei |mit |für |auf )?(.+)|(und|auch|also) (wie |was )?(dann |denn |eigentlich |auch )?(bei |mit |für |auf |zu |in )?(.+)|(also |und )?(bei|mit|für|auf) (.+) (geht das|gilt das|funktioniert das|klappt das|ist das) (auch|genauso|ebenso|anders)|(so |and |ok |okay |well )?(what about|how about|what if|what happens with|what do i do with|what should i do with|does (that|this|it) (also |still )?(work|apply)( for| with| to| on)?) (.+)|(and|also) (for |with |on |in |about )?(.+)|(for|with|on) (.+) (does (this|that|it) (still |also )?(work|apply)|would (this|that|it) work))$")
    private static let functional = Set("a about also am an and anders apply as auch auf aus bei beim bitte dann das dazu dein deine deinen deiner dem den denn der des die diese diesem diesen dieser do does ebenso eigentlich ein eine einem einen einer eines es for funktioniert für fürs geht genauso gilt gleichen happens how ich if im in ist it klappt mach mache mal mein meine meinem meinen meiner mit my na naja noch nochmal ok okay on our please sag same selben should sieht so steht still that the their these this those to too und unser unsere unserem unseren vom was well what wie with work would wäre wärs your zu zum zur".split(separator: " ").map(String.init))
    private static let qualifiers = Set("besser bigger different dry erste ersten first große großen größere größeren irregular kleine kleinen lange langen large last left letzte letzten linke linken longer längere längeren neue neuen new next nächste nächsten other rechte rechten return right schnellere schnelleren second short shorter small smaller trockene trockenen trockener unregelmäßige unregelmäßigen zweite zweiten".split(separator: " ").map(String.init))
    private static let actions = Set("adjust anpassen auswählen bekomme beobachte besser can change check could do du einstellen erhöhen hilft how i ich if improve kann könnte machen man move muss nutzen prüfen sauber should sollte use verbessere verbessern verwende verwenden verändere was we what wie wir ändere ändern".split(separator: " ").map(String.init))
    private static let generic = Set("aufnahme bewegung bild board call change changes cut day dry fall farbe fehler feld film frame gang hand hands holders inside jump key keys later left light longer morning nehmen opening people place plan platz point punkt rand right role rolle schritt seite set shooting shot side sound space sprache sprung tag tempo time weathering work zeit zug".split(separator: " ").map(String.init))

    private func linguistic(_ text: String, _ confidence: Confidence, _ link: Link) -> Bool {
        guard text.utf8.count <= 160, let key = topics.current?.lowercased(), recentKey == key,
              let frame = frames[key], frame.depth < 4, let profile = profiles[key] else { return false }
        switch link {
        case .none: break
        case .cue(let word):
            if Self.contextWord(word) != nil { return false }
        default: return false
        }
        var line = text.lowercased().precomposedStringWithCanonicalMapping
            .replacingOccurrences(of: "’", with: "'")
            .split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        guard line.hasSuffix("?") else { return false }
        line.removeLast()
        line = line.replacingOccurrences(of: ", ", with: " ")
        let tokens = line.split(separator: " ").flatMap { Self.expand(String($0)) }
        guard (3...16).contains(tokens.count), tokens.allSatisfy({ $0.allSatisfy { $0.isLetter } }) else { return false }
        let normalized = tokens.joined(separator: " ")
        let explicit = Self.phrase.firstMatch(in: normalized, range: NSRange(normalized.startIndex..., in: normalized)) != nil
        let words = Set(tokens)
        guard words.isDisjoint(with: Self.excluded),
              !tokens.dropFirst().contains(where: { $0 == "and" || $0 == "und" }) else { return false }
        let raw = Self.candidate(text)
        guard !raw.conflict else { return false }
        let matching = Self.domains.indices.filter { i in
            Self.similarity(Self.domains[i].vector,profile) >= 0.80 &&
            Self.similarity(Self.domains[i].vector,frame.vector) >= 0.80
        }
        guard matching.count == 1, let i = matching.first else { return false }
        if let v = raw.vector, Self.similarity(v,Self.domains[i].vector) < 0.80 { return false }
        if frame.depth >= 2 { return Self.implied(tokens, i, frame) }
        if Self.continuation19(tokens, i) || Self.implied(tokens, i, frame) || Self.transfer(tokens, i, frame.role) || Self.relates(tokens, i, frame.aspect) || Self.infer(tokens, active: i) == i { return true }
        if !explicit && (confidence == .strong || confidence == .supported || words.isDisjoint(with: Self.actions)) {
            return false
        }
        var content = words.subtracting(Self.functional).subtracting(Self.qualifiers)
        if !explicit { content.subtract(Self.actions) }
        guard !content.isEmpty, content.isSubset(of: Self.vocabulary[i]),
              !content.isSubset(of: Self.generic) else { return false }
        if !explicit && content.count < 2 && !Self.hints[i].contains(content.first!) { return false }
        return !Self.vocabulary.indices.contains { $0 != i && content.isSubset(of: Self.vocabulary[$0]) }
    }

    private static func expand(_ token: String) -> [String] {
        switch token {
        case "beim": return "bei dem".components(separatedBy: " ")
        case "im": return "in dem".components(separatedBy: " ")
        case "am": return "an dem".components(separatedBy: " ")
        case "fürs": return "für das".components(separatedBy: " ")
        case "fuers": return "für das".components(separatedBy: " ")
        case "fuer": return "für".components(separatedBy: " ")
        case "zum": return "zu dem".components(separatedBy: " ")
        case "zur": return "zu der".components(separatedBy: " ")
        case "sieht's": return "sieht es".components(separatedBy: " ")
        case "siehts": return "sieht es".components(separatedBy: " ")
        case "geht's": return "geht es".components(separatedBy: " ")
        case "gehts": return "geht es".components(separatedBy: " ")
        case "wär's": return "wärs".components(separatedBy: " ")
        case "wie's": return "wie es".components(separatedBy: " ")
        default: return [token]
        }
    }

    private func canResolve(_ text: String, _ confidence: Confidence, _ link: Link) -> Bool {
        guard case .none = link, text.utf8.count <= 160, let key = topics.current?.lowercased(),
              recentKey == key, let frame = frames[key], let profile = profiles[key],
              frame.depth < 2, Self.similarity(frame.vector,profile) >= 0.80 else { return false }
        let line = text.lowercased().precomposedStringWithCanonicalMapping
            .split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        guard line.last == "?", line.dropLast().allSatisfy({ $0.isLetter || $0 == " " }) else { return false }
        let tokens = line.dropLast().split(separator: " ").map(String.init)
        guard (3...16).contains(tokens.count) else { return false }
        let explicit = ["und bei ", "und mit ", "und für ", "und wenn ", "what about ", "and with ",
                        "and for ", "how about ", "gilt das ", "does that "].contains { line.hasPrefix($0) }
        guard explicit || confidence == .weak || confidence == .ambiguous || confidence == .unscored else { return false }
        let raw = Self.candidate(text)
        guard !raw.conflict else { return false }
        let matches = Self.domains.indices.filter { i in
            Self.similarity(Self.domains[i].vector,profile) >= 0.80 &&
            Self.similarity(Self.domains[i].vector,frame.vector) >= 0.80
        }
        guard matches.count == 1, let i = matches.first else { return false }
        if let v = raw.vector, Self.similarity(v,Self.domains[i].vector) < 0.80 { return false }
        let words = Set(tokens)
        guard words.isDisjoint(with: Self.excluded),
              !Self.domains.indices.contains(where: { $0 != i && !words.isDisjoint(with: Self.domains[$0].strong) })
            else { return false }
        let domain = Self.domains[i]
        let cues = domain.strong.union(domain.weak).union(Self.hints[i])
        let content = words.subtracting(Self.fillers)
        guard content.isSubset(of: cues), content.count >= (explicit ? 1 : 2) else { return false }
        let joins = tokens.indices.filter { tokens[$0] == "and" || tokens[$0] == "und" }.filter { $0 > 0 }
        if joins.count > 1 { return false }
        if let j = joins.first {
            guard tokens[..<j].contains(where: content.contains),
                  tokens[(j+1)...].contains(where: content.contains) else { return false }
        }
        return true
    }

    public func begin(_ text: String, language: GodaiClarifier.Language) -> Result {
        lock.lock(); defer { lock.unlock() }
        pending = nil
        let link = Self.link(text)
        let before = topics.current
        let step: GodaiTopics.Step
        let (evidence, confidence) = Self.assessment(text)
        let contextual = canResolve(text, confidence, link) || linguistic(text, confidence, link)
        recentKey = nil
        if contextual {
            step = topics.begin(text, language: language)
            if case .dialogue(.ready(let work)) = step, case .standard = work.turn.decision,
               before == topics.current {
                return wrap(step, .specific, contextual: true)
            }
        } else if case .specific = link {
            step = topics.begin(text, language: language)
        } else if evidence.conflict {
            step = topics.begin(text, language: language)
            if case .dialogue(.ready(let work)) = step, case .standard = work.turn.decision {
                if let topic = topics.current { frames[topic.lowercased()] = nil }
                _ = topics.cancel(work)
                return .needsContext(confidence == .weak ? .uncertain : .ambiguous)
            }
        } else if let vector = evidence.vector {
            selectForRepeatedEnding(text, vector, language)
            step = topics.beginSemantic(text, language: language, space: GodaiLocalEmbedding.space, vector: vector)
        } else {
            step = topics.beginSemantic(text, language: language)
        }
        return wrap(step, before == topics.current ? link : .none)
    }

    public func reply(_ prompt: GodaiClarifier.Prompt, answer: String) -> Result {
        lock.lock(); defer { lock.unlock() }
        recentKey = nil
        return wrap(topics.reply(prompt, answer: answer), .none)
    }

    private func wrap(_ step: GodaiTopics.Step, _ link: Link, contextual: Bool = false) -> Result {
        guard case .dialogue(.ready(let work)) = step, let topic = topics.current else {
            switch step {
            case .dialogue(.terminal), .dialogue(.ask), .reference:
                if let name = topics.current { frames[name.lowercased()] = nil }
            default: break
            }
            return .step(step)
        }
        let key = topic.lowercased()
        let previous = frames.removeValue(forKey: key)
        var ref = work.turn.reference
        var vector: [Double]?
        var depth = 0
        if case .standard(let original) = work.turn.decision {
            vector = Self.encode(original)
            if let v = vector, let profile = profiles[key], Self.similarity(v,profile) < 0.80 {
                vector = nil
            }
            func missing(_ reason: Reason) -> Result {
                _ = topics.cancel(work)
                return .needsContext(reason)
            }
            switch link {
            case .none: break
            default:
                guard let previous else { return missing(.missing) }
                if previous.depth >= 4 { return missing(.limit) }
                if previous.depth >= 2 {
                    guard let profile = profiles[key], Self.similarity(previous.vector,profile) >= 0.80
                        else { return missing(.limit) }
                    if case .previous = link { return missing(.limit) }
                }
                vector = previous.vector
                if case .cue(let word) = link {
                    guard let cue = Self.contextWord(word),
                          Self.similarity(cue, previous.vector) >= 0.80 else { return missing(.mismatch) }
                    let mixed = zip(previous.vector, cue).map { $0 * 3 + $1 }
                    let norm = Self.similarity(mixed, mixed).squareRoot()
                    let candidate = mixed.map { $0 / norm }
                    if let profile = profiles[key], Self.similarity(candidate,profile) < 0.80 {
                        return missing(.mismatch)
                    }
                    vector = candidate
                }
                if Self.mismatch(original, previous.agreement) ||
                    Self.mismatch(Self.tokens17(original).filter { !Self.incidental.contains($0) }.joined(separator: " "), previous.agreement) { return missing(.mismatch) }
                ref = previous.reference
                depth = previous.depth + 1
            }
        }
        // Only a validated predicate may carry the grammatical focus into the next reply.
        var carried: (Int,Int)?
        if contextual, let previous, let id = previous.role, case .standard(let original) = work.turn.decision,
           Self.implied(Self.tokens17(original), Self.roles[id].domain, previous) {
            carried = (id,previous.agreement)
        }
        let item = Request(work, topic, ref, vector, depth, contextual, carried)
        pending = item
        return .ready(item)
    }

    public func finish(_ item: Request, answer: String? = nil) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard pending === item else { return false }
        pending = nil
        guard topics.finish(item.work, answer: answer) else { return false }
        if let answer, let vector = item.vector {
            let ref = GodaiContext.Reference(text: answer, source: "", revision: "")
            recentKey = item.topic.lowercased()
            frames[item.topic.lowercased()] = Frame(reference: ref, vector: vector, depth: item.depth, aspect: Self.aspect(item), role: item.carried?.0 ?? Self.role(item, vector), agreement: item.carried?.1 ?? Self.agreement(item))
        }
        return true
    }
    public func cancel(_ item: Request) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard pending === item else { return false }
        pending = nil
        return topics.cancel(item.work)
    }
    public func forget(_ name: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard topics.forget(name) else { return false }
        let key = name.lowercased()
        frames[key] = nil
        recentKey = nil
        profiles[key] = nil
        if pending?.topic.lowercased() == key { pending = nil }
        return true
    }
    private func reset() { recentKey = nil; pending = nil; frames.removeAll(); profiles.removeAll() }
    public func clear() { lock.lock(); defer { lock.unlock() }; reset(); topics.clear() }
    public func close() { lock.lock(); defer { lock.unlock() }; reset(); topics.close() }
}
