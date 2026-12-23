import Algorithm.Search (aStar, bfs)
import Data.List (genericLength)
import Data.List.Split (splitOn)
import Data.Map (Map, (!))
import qualified Data.Map as M
import Linear.V2 (V2 (..))

type Position = V2 Int

type Region = (Map Position Integer, [Position])

press :: Map Position a -> [Position] -> [[Position]]
press open robots = [move side <$> robots | side <- sides]
  where
    sides = [V2 0 1, V2 1 0, V2 0 (-1), V2 (-1) 0]
    move side pos = if M.member (pos + side) open then pos + side else pos

parse :: String -> Region
parse region = (M.mapMaybeWithKey steps grid, M.keys (M.filter (== '@') grid))
  where
    grid =
      M.fromList
        [ (V2 r c, tile)
        | (r, row) <- zip [0 ..] (lines region),
          (c, tile) <- zip [0 ..] row,
          tile /= '#'
        ]
    steps pos _ = genericLength <$> bfs (press grid) sheltered [pos]
    sheltered = all (\pos -> grid ! pos == 'S')

part1 :: Region -> Integer
part1 (steps, robots) = sum [steps ! pos | pos <- robots]

part2 :: Region -> Integer
part2 (steps, robots) = maybe 0 fst $ aStar (press steps) cost furthest sheltered robots
  where
    cost _ _ = 1
    furthest = maximum . map (steps !)
    sheltered = (== 0) . furthest

main :: IO ()
main = do
  regions <- map parse . splitOn "\n\n" <$> readFile "day10.in"
  let solve part = product (map part regions)
  print $ solve part1
  print $ solve part2
