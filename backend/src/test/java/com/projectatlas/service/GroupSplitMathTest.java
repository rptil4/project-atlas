package com.projectatlas.service;
import org.junit.jupiter.api.Test;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import static org.junit.jupiter.api.Assertions.*;
class GroupSplitMathTest {
  @Test void equalSplitDistributesRemainderWithoutLosingPaise() {
    List<Long> shares = GroupSplitMath.equalShares(10000, 3);
    assertEquals(List.of(3334L, 3333L, 3333L), shares);
    assertEquals(10000L, shares.stream().mapToLong(Long::longValue).sum());
  }
  @Test void equalSplitWorksWhenTotalIsSmallerThanParticipantCount() {
    assertEquals(List.of(2L, 2L, 1L), GroupSplitMath.equalShares(5, 3));
  }
  @Test void amountConversionRoundsToNearestPaise() {
    assertEquals(1235L, GroupSplitMath.toCents(12.345));
    assertEquals(1234L, GroupSplitMath.toCents(12.344));
  }
  @Test void settlementsClearDebtorsAgainstCreditors() {
    Map<Long, Long> balances = new LinkedHashMap<>();
    balances.put(null, -5000L); balances.put(1L, 3000L); balances.put(2L, 2000L);
    assertEquals(List.of(new GroupSplitMath.Transfer(null, 1L, 3000L),
      new GroupSplitMath.Transfer(null, 2L, 2000L)), GroupSplitMath.settlements(balances));
  }
  @Test void rejectsInvalidEqualSplitInputs() {
    assertThrows(IllegalArgumentException.class, () -> GroupSplitMath.equalShares(0, 2));
    assertThrows(IllegalArgumentException.class, () -> GroupSplitMath.equalShares(100, 0));
  }
}