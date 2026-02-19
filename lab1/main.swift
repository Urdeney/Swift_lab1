/*
 1 2 3
 4 5 6
 7 8 9
 */
class GameCell{
    var number: Int
    var symbol: SymbolType
    var value: Int
    
    
    init(_ number: Int, _ symbol: SymbolType,_ value: Int) {
        self.number = number
        self.symbol = symbol
        self.value = value
    }
}

enum SymbolType {case CROSS, ZERO, NONE
    func getShort() -> String {
        switch self {
        case .CROSS:
            return "x"
        case .ZERO:
            return "o"
        case .NONE:
            return "-"
        }
    }
}

protocol IObserver {
    var playerSymbol: SymbolType {get set}
    func Update(_ obj: IObservable);
}

protocol IObservable: AnyObject {
    var field : [GameCell] {get set}
    var listObserves : Dictionary<SymbolType, IObserver> {get set}
    var isGameFinished: Bool  {get set}
    var currentObserver: SymbolType {get set}
    
    func RegisterObserver(_ o: IObserver)
    func RemoveObserver(_ o: IObserver)
    func RunGame()
    
    func printPlayingField () -> String
}

protocol GameStatusCheckerDelegate {
    func CheckIsGameIsEnded(_ gameField: [GameCell], _ gameStatus: SymbolType, _ gameFlag: inout Bool)
}

class GameCellStatusChecker : GameStatusCheckerDelegate {
    func CheckIsGameIsEnded(_ gameField: [GameCell], _ gameStatus: SymbolType,_ gameFlag: inout Bool) {
        if (gameFlag == true){
            return
        }
        
        let gameFieldNumbers: [Int] = gameField.filter{$0.symbol == gameStatus}.map { $0.number }
        let numberSet = Set(gameFieldNumbers);
        let isGameWin =
        numberSet.isSuperset(of: Set([1,2,3])) ||
        numberSet.isSuperset(of: Set([4,5,6])) ||
        numberSet.isSuperset(of: Set([7,8,9])) ||
        numberSet.isSuperset(of: Set([1,4,7])) ||
        numberSet.isSuperset(of: Set([2,5,8])) ||
        numberSet.isSuperset(of: Set([3,6,9])) ||
        numberSet.isSuperset(of: Set([1,5,9])) ||
        numberSet.isSuperset(of: Set([3,5,7]))
        
        if (isGameWin == true) {
            gameFlag = isGameWin
            print("Победил игрок \(gameStatus)")
            return
        }
        
        if (gameField.filter{$0.symbol == SymbolType.NONE}.isEmpty && gameFlag == false){
            gameFlag = true
            print("Ничья")
            return
        }
    }
}


class PlayingField : IObservable {
    var field : [GameCell] = [
        GameCell(1,SymbolType.NONE,3),
        GameCell(2,SymbolType.NONE,2),
        GameCell(3,SymbolType.NONE,3),
        GameCell(4,SymbolType.NONE,2),
        GameCell(5,SymbolType.NONE,4),
        GameCell(6,SymbolType.NONE,2),
        GameCell(7,SymbolType.NONE,3),
        GameCell(8,SymbolType.NONE,2),
        GameCell(9,SymbolType.NONE,3)]
    var listObserves : Dictionary<SymbolType, IObserver> = [:]
    var isGameFinished: Bool = false
    var currentObserver: SymbolType = SymbolType.NONE
    var checkerDelegate: GameStatusCheckerDelegate = GameCellStatusChecker()
    
    func RegisterObserver(_ o: any IObserver) {
        self.listObserves[o.playerSymbol] = o
    }
    
    func RemoveObserver(_ o: any IObserver) {
        self.listObserves.removeValue(forKey: o.playerSymbol)
    }
    
    func RunGame() {
        while (isGameFinished == false) {
            for (key, val) in listObserves {
                if (isGameFinished == false) {
                    val.Update(self)
                    currentObserver = key
                    print(printPlayingField())
                    print("-----------")
                }
                checkerDelegate.CheckIsGameIsEnded(field, currentObserver, &isGameFinished)
                
            }
        }
    }
    
    
    func printPlayingField () -> String {
        var output = ""
        for i in 0..<3 {
            for j in 0..<3 {
                let index = i * 3 + j
                output += self.field[index].symbol.getShort() + " "
            }
            output.append("\n")
        }
        return output
    }
    
    
}

class Player : IObserver {
    var playerSymbol: SymbolType
    
    init(_ playerType: SymbolType, _ playingField: IObservable){
        self.playerSymbol = playerType
        playingField.RegisterObserver(self)
    }
    
    func Update(_ obj: IObservable) {
        let freeCells: [GameCell] = obj.field.filter{$0.symbol == SymbolType.NONE}
        let freeMax = freeCells.map{$0.value}.max()
        let selectedCell = freeCells.filter{$0.value == freeMax}.randomElement()
        selectedCell?.symbol = playerSymbol
    }
    
}

func main (){
    let PlayingField = PlayingField()
    let playerCross = Player(SymbolType.CROSS, PlayingField)
    let playerZero = Player(SymbolType.ZERO, PlayingField)
    PlayingField.RegisterObserver(playerCross)
    PlayingField.RegisterObserver(playerZero)
    
    PlayingField.RunGame()
}

main()
