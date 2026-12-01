use strict; use warnings;
open my $fh, '<', $ARGV[0] or die; local $/; my $text = lc <$fh>; close $fh;
my %counts; my $total = 0;
for my $w (split ' ', $text) { $counts{$w}++; $total++; }
my ($bw) = sort { $counts{$b} <=> $counts{$a} or $a cmp $b } keys %counts;
print "$total ", scalar(keys %counts), " $bw $counts{$bw}\n";
