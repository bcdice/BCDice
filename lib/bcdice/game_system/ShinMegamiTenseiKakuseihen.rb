# frozen_string_literal: true

module BCDice
  module GameSystem
    class ShinMegamiTenseiKakuseihen < Base
      # ゲームシステムの識別子
      ID = 'ShinMegamiTenseiKakuseihen'

      # ゲームシステム名
      NAME = '真・女神転生TRPG 覚醒篇'

      # ゲームシステム名の読みがな
      SORT_KEY = 'しんめかみてんせいTRPGかくせいへん'

      # ダイスボットの使い方
      HELP_MESSAGE = <<~INFO_MESSAGE_TEXT
        ・判定
        1D100<=(目標値) でスワップ・通常・逆スワップ判定を判定。
        威力ダイスは nU6[6] (nはダイス個数)でロール可能です。
      INFO_MESSAGE_TEXT

      # ゲーム別成功度判定(1d100)
      # ゲーム別成功度判定(1d100)
      def result_1d100(total, dice_total, cmp_op, target)
        return nil if target == '?'
        return nil unless cmp_op == :<=

        dice1, dice2 = split_tens(dice_total)

        total1 = dice1 * 10 + dice2
        total2 = dice2 * 10 + dice1

        # ゾロ目
        isRepdigit = (dice1 == dice2)

        branch_totals = [[total1, total2].min, total % 100, [total1, total2].max]
        branch_results = branch_totals.map { |branch_total| getCheckResult(target, branch_total, isRepdigit) }

        result = "スワップ"
        result += getCheckResultText(target, branch_totals[0], isRepdigit)
        result += "／通常"
        result += getCheckResultText(target, branch_totals[1], isRepdigit)
        result += "／逆スワップ"
        result += getCheckResultText(target, branch_totals[2], isRepdigit)

        Result.new(result).tap do |r|
          if branch_results.all? { |branch_result| ["成功", "絶対成功"].include?(branch_result) }
            r.success = true
            r.critical = branch_results.all? { |branch_result| branch_result == "絶対成功" }
          elsif branch_results.all? { |branch_result| ["失敗", "絶対失敗"].include?(branch_result) }
            r.failure = true
            r.fumble = branch_results.all? { |branch_result| branch_result == "絶対失敗" }
          end
        end
      end

      def split_tens(value)
        value %= 100

        ones = value / 10
        tens = value % 10

        return [ones, tens]
      end

      def getCheckResultText(diff, total, isRepdigit)
        checkResult = getCheckResult(diff, total, isRepdigit)
        text = format("(%02d)", total) + checkResult
        return text
      end

      def getCheckResult(diff, total, isRepdigit)
        if diff >= total
          return getSuccessResult(isRepdigit)
        end

        return getFailResult(isRepdigit)
      end

      def getSuccessResult(isRepdigit)
        if isRepdigit
          return "絶対成功"
        end

        return "成功"
      end

      def getFailResult(isRepdigit)
        if isRepdigit
          return "絶対失敗"
        end

        return "失敗"
      end
    end
  end
end
