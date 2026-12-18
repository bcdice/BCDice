# frozen_string_literal: true

module BCDice
  module GameSystem
    class GensouNarratograph < Base
      # ゲームシステムの識別子
      ID = "GensouNarratograph"

      # ゲームシステム名
      NAME = "幻想ナラトグラフ"

      # ゲームシステム名の読みがな
      SORT_KEY = "けんそうならとくらふ"

      HELP_MESSAGE = <<~TEXT
        ■ 行為判定 (nGN>=x)
          nD6のダイスロールをして、x 以上の出目が1個以上あれば成功。
          出目6が1個以上あればスペシャル。出目が全て1ならファンブル。

        ■ 表
        - 変調表 (WT)
      TEXT

      TABLES = {
        "WT" => DiceTable::Table.new(
          "変調表",
          "1D6",
          [
            "だるい",
            "スランプ",
            "二日酔い",
            "怪我",
            "不機嫌",
            "疲れた",
          ]
        ),
      }.freeze

      register_prefix('\d+GN>=\d+', TABLES.keys)

      def eval_game_system_specific_command(command)
        roll_gn(command) || roll_tables(command, TABLES)
      end

      private

      def roll_gn(command)
        m = /^(\d+)GN>=(\d+)$/.match(command)
        return nil unless m

        times = m[1].to_i
        target = m[2].to_i

        dice_list = @randomizer.roll_barabara(times, 6)

        result =
          if dice_list.count(6) >= 1
            Result.critical("スペシャル")
          elsif dice_list.count(1) == times
            Result.fumble("ファンブル")
          elsif dice_list.count { |dice| dice >= target } >= 1
            Result.success("成功")
          else
            Result.failure("失敗")
          end

        result.text = "(#{command}) ＞ [#{dice_list.join(', ')}] ＞ #{result.text}"

        return result
      end
    end
  end
end
