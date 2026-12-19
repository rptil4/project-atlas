package com.projectatlas.service;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
public final class GroupSplitMath {
  private GroupSplitMath() {}
  public static long toCents(Double amount) {
    if (amount == null || !Double.isFinite(amount)) throw new IllegalArgumentException("Amount must be finite");
    return BigDecimal.valueOf(amount).setScale(2, RoundingMode.HALF_UP).movePointRight(2).longValueExact();
  }
  public static List<Long> equalShares(long totalCents, int count) {
    if (totalCents <= 0 || count <= 0) throw new IllegalArgumentException("Positive total and participant count required");
    long base = totalCents / count;
    long remainder = totalCents % count;
    List<Long> result = new ArrayList<>(count);
    for (int i = 0; i < count; i++) result.add(base + (i < remainder ? 1 : 0));
    return List.copyOf(result);
  }
  public static List<Transfer> settlements(Map<Long, Long> balances) {
    List<Node> creditors = new ArrayList<>(), debtors = new ArrayList<>();
    for (Map.Entry<Long, Long> entry : balances.entrySet()) {
      if (entry.getValue() > 0) creditors.add(new Node(entry.getKey(), entry.getValue()));
      else if (entry.getValue() < 0) debtors.add(new Node(entry.getKey(), -entry.getValue()));
    }
    List<Transfer> result = new ArrayList<>();
    int ci = 0, di = 0;
    while (ci < creditors.size() && di < debtors.size()) {
      Node creditor = creditors.get(ci), debtor = debtors.get(di);
      long amount = Math.min(creditor.amount, debtor.amount);
      result.add(new Transfer(debtor.id, creditor.id, amount));
      creditor.amount -= amount; debtor.amount -= amount;
      if (creditor.amount == 0) ci++;
      if (debtor.amount == 0) di++;
    }
    return List.copyOf(result);
  }
  public record Transfer(Long fromId, Long toId, long amountCents) {}
  private static final class Node {
    private final Long id; private long amount;
    private Node(Long id, long amount) { this.id = id; this.amount = amount; }
  }
}