---
title: "97 Experiments, 68 Bugs, Zero Breakthroughs"
subtitle: "Building a Falsification Harness for Cryptographic Claims"
date: 2026-12-12 21:00:00 -0500
description: "97 experiments on RSA factoring, 79,860 real keys and OpenSSL 3.5.9's post-quantum code: no breakthroughs, 68 silent bugs, and the controls that caught them."
tags: [cryptography, RSA, OpenSSL, post-quantum, research methods, AI]
image: /blog/assets/img/97-experiments-68-bugs.png
image_width: 1200
image_height: 630
image_alt: "CUPPS.LOG: 97 experiments, 68 bugs, 0 breakthroughs. Building a falsification harness for cryptographic claims."
math: true
---

This project started with a familiar, bad idea: using evolutionary search, 3D geometric heuristics, signal streams, and machine learning to factor semiprimes faster than classical number theory. Early runs produced exciting numbers—a learned model claiming 100% accuracy in 14.9 checks, an evolved rule surviving past local reachability ceilings, and a real-world statistical anomaly in live RSA keys.

Every single one of those early wins was either a measurement artifact or a rediscovery of published work.

Over 97 numbered experiments—spanning integer factorization, lattice attacks, GPU Montgomery arithmetic, 79,860 real-world RSA keys, and OpenSSL 3.5.9's post-quantum ML-KEM and ML-DSA implementations—the project turned into something far more useful than a factoring heuristic: a **falsification harness** designed to kill plausible-looking findings before they become claims, accompanied by a forensic log of **68 concrete bugs** where wrong code produced believable numbers instead of crashing.

Nothing in this work breaks RSA or improves any asymptotic factoring exponent. What survived is a set of hardened empirical measurements on modern OpenSSL, two closed-form statistical limits on corpus scanning, and a practical playbook for catching silent failure modes in both cryptographic benchmarking and multi-model AI-assisted research.

---

## 1. How Early "Wins" Died Under Controls

The original harness kept reporting discoveries until every claim was paired with a control specifically engineered to refute it. Five early results illustrate how easily a benchmark lies:

| Early Claim | What Looked Real | What Killed It |
|---|---|---|
| **ML candidate reranking** | 100% solve rate at "14.9 checks" | The feature vector contained `(N mod cand)/N`—performing ~1,800 uncharged trial divisions inside feature extraction while reporting only the final 3 GCDs ($$60\times$$ slower on wall-clock) |
| **3D geometry & signal streams** | Survived 4 octaves past a stride-1 sweep | A density-matched random sampler copying its own offset histogram beat it by up to 19 points (98.7% vs. 79.3% at gap $$2^9$$) because deterministic walks cluster and revisit |
| **9-gene evolved rules** | 90% solve rate at gap $$2^9$$ | A 2-knob textbook stride + small-prime wheel scored 100.0% at gap $$2^9$$ and 15.3% vs. 0.7% at gap $$2^{13}$$ |
| **ML per-$$N$$ parameter selection** | Beat chance (35.0% vs. 11.7%) | Matched the best fixed config (35.7%, $$p = 0.601$$) and gained only $$+0.7$$ pts on its own training set; an oracle check showed only 7.7 pts of headroom existed |
| **Landscape tilt prediction** | Beat 0.50 on all 3 regularized models | Classes were imbalanced (138/400 tilted toward $$p$$), so guessing the majority class scored 0.650—matching the best model ($$+0.000$$ lift) |

Measuring the factoring landscape directly explained why every positional and metaheuristic method—simulated annealing, particle swarm, genetic algorithms, and shape walks—failed identically. Pooled across instances, $$N \bmod x$$ shows zero correlation with distance to $$p$$, but per instance the landscape is not flat: 66% of 120 tested semiprimes fell outside $$[0.15, 0.85]$$ greedy-toward-$$p$$ rates, meaning a hill-climber flips one coin per instance and walks faithfully in a direction fixed by the unknown factor gap. Evaluating a heuristic on a handful of semiprimes evaluates five coin flips, not thousands of search steps.

The same control discipline caught bugs inside classical algorithms too:

* **Silent parameter clamps (Bug 12):** Tuning MPQS's factor base bound `qs_bound` up to 25,000 reported 25,000 as optimal while `MorphRule.__post_init__` silently clamped it at 20,000 and capped the sieve half-interval at 60,000—making every published 112-bit MPQS timing roughly $$2\times$$ slower than necessary.
* **Profile inversion (Result 21):** Vectorizing the MPQS sieve in NumPy delivered a $$9.5\text{--}11.5\times$$ speedup (15.82 s to 1.38 s at 128 bits) with byte-identical relation counts, flipping the 112-bit matched-time comparison against ECM from a statistical tie (100% vs. 98%) to a decisive win (100% MPQS at 199 ms/key vs. 22% ECM at 184 ms/key, $$p = 1.04 \times 10^{-35}$$). Because vectorizing shrank trial-division scan share to 15%, two textbook MPQS optimizations—resieving and the large-prime variation—actively slowed the code down.
* **Per-instance variance (Results 30–32):** Extrapolating MPQS scaling to 192 bits on $$n = 2$$ keys (237.8 s vs. predicted 105 s) appeared to refute the scaling fit; expanding to $$n = 10$$ revealed a $$6.1\times$$ spread (69.1 s to 422.4 s, mean 158.0 s, 95% CI 96.7–219.3 s), forcing a full withdrawal of the refutation.

---

## 2. The Originality Audit: Retracting Seven Claims in One Day

Midway through the project, seven structural results looked potentially novel—including a unified "margin law" predicting four lattice attacks (Coppersmith, ROCA, implicit LSB, implicit MSB) plus Boneh–Durfee to within 0.60%, a 4-dimensional orthogonal difficulty taxonomy, a group-redraw explanation for run-determined vs. instance-determined factoring methods, and a real-world RSA residue bias.

A strict prior-art audit retracted **every single novelty claim**. Every failure stemmed from the same mistake: searching the literature using this project's own coinages instead of the field's established terms.

| Project Coinage | Field Vocabulary | Audited Status |
|---|---|---|
| "The margin law" (Results 36, 76, 77) | Coppersmith / Howgrave–Graham determinant condition & LLL successive-minima accounting | **KNOWN (reproduction).** Worse, matching Boneh–Durfee's 0.284 to 0.60% was circular validation (Bug 51)—Boneh–Durfee *derive* 0.284 from that exact determinant criterion |
| "Orthogonal difficulty dimensions" (Results 42, 60) | Empirical hardness models / algorithm selection (ECM vs. QS vs. NFS) | **UNPUBLISHED MEASUREMENT** in a toy regime (48–120 bits); the underlying principle is standard practice above 330 bits |
| "Group-redraw mechanism" (Results 50, 62, 64) | Randomized restarts / curve & class-group resampling | **KNOWN** textbook explanation for ECM and SQUFOF over Pollard $$p - 1$$; confirmed empirically at 96 bits ($$p - 1$$ overdispersion $$16.27 > p + 1$$ $$9.09 > \text{ECM } 1.16 \approx \text{rho } 0.94$$) |
| "Orthogonality doesn't make a portfolio pay" (Result 53) | Algorithm portfolios, risk-return mean-variance (Gomes & Selman) | **KNOWN** mechanism (low-variance `rho` sets a floor that round-robin portfolios cannot beat) |
| "Learnability ladder & verification symmetry" (Results 43, 44) | Partial key exposure & quadratic-residue sieving | **KNOWN / elementary.** Reconciles why $$N$$ determines unbounded information about $$p + q$$ (1.000 bit per odd prime) as non-solvable rejection constraints |
| "Corpus detectability decay" (Result 68) | Biased RSA keys / origin attribution (Švenda et al., 2016) | **QUANTIFIES KNOWN:** closed-form $$1/(r - 2)^3$$ bound on a qualitatively published observation |
| "Modulus bias attenuation" (Result 72) | Prime-vs.-modulus bias visibility (Švenda et al., 2016) | **QUANTIFIES KNOWN:** closed-form quadratic attenuation rule |

This forced a permanent epistemic rule for the rest of the lab: retire the word "novel," search with field terminology and upstream changelogs *before* running the experiment, and classify every output strictly as `KNOWN`, `QUANTIFIES KNOWN`, `UNPUBLISHED MEASUREMENT`, or `UNCHECKED`.

---

## 3. Real-World RSA Forensics Across 79,860 Keys (and Answering `openssl#33565`)

To break out of synthetic benchmarks, the lab collected three public RSA populations: **60,532** distinct Certificate Transparency moduli (from 62,684 entries), **16,082** distinct Tor relay keys (8,042 same-relay identity/onion pairs, unscreened by CAs), and **3,246** distinct DNSSEC RSA moduli.

### Zero Factorable Keys, Cleared Up to $$10^8$$

Batch GCD, ROCA detection (with planted-flaw positive controls verified 6/6), Fermat checks, small-factor sweeps, and quadratic-residue profiling found **zero factorable keys** across all CT and Tor moduli (76,614 distinct; the 3,246 DNSSEC moduli entered only the mod-3 analysis below, so this "zero factorable" result spans 76,614 keys, not all 79,860), including zero shared primes among the 8,042 same-relay Tor pairs. A product-tree batch trial division cleared all **5,761,454 odd primes below $$10^8$$** ($$\pi(10^8) = 5{,}761{,}455$$ including 2) against every CT and Tor key in roughly three minutes with zero hits. To price deeper sweeps, a custom 2048-bit 32-limb CIOS Montgomery CUDA kernel was verified 4,096/4,096 bit-exact against Python and benchmarked at **69.9 M montmul/s** on a consumer RTX 3060—**$$210\times$$ faster than GMP** (0.3323 M/s), bringing a $$2^{60}$$ corpus ECM sweep ($$B_1 = 10^5$$, 100 curves) down from 0.6 core-years to **27.0 GPU hours**.

### Rediscovering—and Quantifying—OpenSSL's Pre-2020 Bias

A flaw-agnostic residue sweep over $$N \bmod r$$ (which localized all 14 primorial primes of a planted ROCA control with zero false positives) flagged exactly one modulus on live keys: **$$r = 3$$**. Real keys showed $$N \equiv 1 \pmod 3$$ at **53.10%** in CT ($$p = 2.3 \times 10^{-30}$$), **53.11%** in Tor ($$p = 7.2 \times 10^{-12}$$), and **70.02%** in DNSSEC. Cross-referencing Tor Onionoo `first_seen` timestamps and 20-year descriptor archives showed pre-2020 keys were **100.00%** constrained (9,089 identity and 20,509 fresh onion keys in June 2015 both hit ~100%), transitioning sharply in 2020–2021. Reading OpenSSL's source localized the constraint to an unconditional `<= 1` sieve check in `probable_prime()` enforcing $$p \not\equiv 1 \pmod r$$ for all 2,047 odd primes ($$3 \le r \le 17863$$) in OpenSSL's 2,048-entry sieve table, gated to safe primes only in **OpenSSL 1.1.1f (31 March 2020)**.

A subsequent prior-art check showed that Švenda et al. (USENIX Security 2016) had already published the mod-3 bias and OpenSSL's own `CHANGES` file explicitly documented the `3..17863` range, the date, and the anti-fingerprinting rationale. Two closed-form results survived that retraction (`QUANTIFIES KNOWN`):

1. **The $$1/(r - 2)^3$$ Corpus-Scanning Limit (Result 68):** Removing one residue class out of $$r - 1$$ per prime shifts $$N \bmod r$$ by $$O(1/r^2)$$ relatively, making the per-key expected log-likelihood ratio decay as $$\approx 1/(r - 2)^3$$. Confirming OpenSSL's 17,863 bound from a corpus of moduli would require **$$2.1 \times 10^{14}$$ keys**—explaining why corpus scans only see small-modulus structure ($$r \le 13$$) and why source inspection was mathematically the only route.
2. **Quadratic Attenuation (Result 72):** Because

   $$P(N \equiv 1 \bmod 3) = 0.5 + 2(x - 0.5)^2,$$

   a prime bias $$x - 0.5$$ is squared in the modulus $$N$$.

### Answering the Open Question in `openssl#33565` (Result 74)

In late 2026, `openssl/openssl#33565` reported that `BN_generate_prime_ex` (`safe = 0`) still emits primes biased modulo small primes due to **sieve-gap weighting** (a survivor $$p$$ with a wider gap behind it is hit more often by a uniform random starting offset). Measuring 24,000 real primes extracted from `openssl genrsa 512` (OpenSSL 3.5.9) confirmed the report—$$P(p \equiv 2 \bmod 3) = \mathbf{52.02\%}$$ ($$p = 1.3 \times 10^{-8}$$), matching all 5/5 predicted top residues across $$r \in \{3, 5, 7, 11, 13\}$$—while bounding the total entropy loss across $$r \le 397$$ at just **0.0282 bits** (0.0056% of a 512-bit prime, non-exploitable). Because of quadratic attenuation, the sieve model's 1.26 pp bias in $$p$$ shrinks $$40\times$$ to 0.0317 pp in $$N$$—explaining why an earlier test on $$N$$ missed it completely at $$0.06\sigma$$.

The one unresolved empirical question in the issue thread was whether the bias reaches real **2048-bit RSA keys**, which OpenSSL routes through `ossl_rsa_sp800_56b_generate_key` rather than `BN_generate_prime_ex`. Extracting **32,000 primes** from real `openssl genrsa 2048` keys on OpenSSL 3.5.9 settled it decisively: **$$P(p \equiv 2 \bmod 3) = 49.75\%$$** ($$\text{SE} = 0.28\text{ pp}$$, $$z = -0.9\sigma$$), excluding the 512-bit bias from real 2048-bit RSA keys at **$$7.2\sigma$$**.

---

## 4. Testing OpenSSL 3.5.9 Post-Quantum Code—and How an $$8.7\sigma$$ A/A Control Saved the Result

With RSA's classical math well-bounded, the lab moved to OpenSSL 3.5.9's new post-quantum primitives (FIPS 203 **ML-KEM-768** and FIPS 204 **ML-DSA-65**) and ECDSA/ECC surfaces.

* **Compliance & Validation Nulls (Results 89, 92, 94, 95):** OpenSSL 3.5.9 passed 8/8 bidirectional NIST P-256 point-validation checks, produced uniform ECDSA nonces across 6,000 signatures (recovering our own key's nonces), passed 9/9 FIPS 203 Section 7.2 encapsulation-key modulus checks (rejecting out-of-range coefficients $$4000, 4095 \ge q = 3329$$ while silently implicit-rejecting corrupted ciphertexts), and rejected 488/488 single-bit flips across the 61-byte ML-DSA-65 hint region plus 60/60 in $$z$$ (0 still verified). *(Scope caveat: single-bit flips verify the unused zero-slot check in `HintBitUnpack`; testing strict ascending index order requires hash-preserving 2-byte adjacent hint swaps, which remains an open follow-up.)*
* **HNP & Generator-State Geometry (Results 88, 90, 91, 96):** On secp256k1, a verified float-Gram-Schmidt LLL recovered private keys 6/6 down to 16 leaked nonce bits from 21 signatures, confirming as *sufficient* the cliff

  $$L > \frac{n + 4.094}{d} + 2.047$$

  — Result 88 used $$d = \lceil\text{predicted}\rceil + 2$$; Result 96 then searched the minimum $$d$$ and found it equal to $$\lceil\text{predicted}\rceil$$ within $$\pm 1$$ integer—in small dimensions ($$\text{dim } 8\text{--}14$$, where LLL already reaches SVP; high-dimension HNP at $$\text{dim } 60\text{--}300$$ still depends heavily on BKZ blocksize).

### The Six-Stage Debugging Arc of ML-KEM Implicit-Rejection Timing

In ML-KEM's Fujisaki–Okamoto transform, valid and invalid ciphertexts execute the same full re-encryption path; a timing difference of **either sign** creates a CCA distinguishing oracle. Trying to measure that cleanly on Windows x86 produced the most instructive sequence of measurement failures in the entire lab:

| Iteration | Setup | Reported Result | Why It Failed (or Passed) |
|---|---|---|---|
| **1. Single-call QPC** | Windows performance counter, $$K = 1$$ | "Resolves 100 ns" | **Bug 62:** 100% of ticks were multiples of 100 ns; injected shifts of 2–50 ns returned identical $$z = -2.03$$ |
| **2. Batched $$K = 500$$ (r93)** | 4.05M decaps/arm, interleaved | Null above ~50 ns/op ($$p = 0.171$$) | Valid gross null, but OS jitter capped sensitivity (and reported SE 9.27 ns was the pooled mean SE instead of the 18.54 ns two-arm SE, Bug 68) |
| **3. Batched $$K = 300$$ min** | Cycle counter minimum | Injected 0–5 ns gave $$p = 0.4979$$ | **Bug 63:** Each 12.6 ms batch exceeded the OS scheduling quantum, so *every* sample was interrupted |
| **4. $$K = 1$$ cycles v1 (r97)** | 900k decaps/arm, raw minimum | Claimed 0.1 ns/op ($$500\times$$ gain) | **Bugs 64–65 & 67:** Python permutation hung; adding any continuous $$\epsilon > 0$$ broke integer-cycle grid ties (flagging 0.0002 cycles as strongly as 2 cycles); arms separated at $$\text{AUC} = 0.4989$$ ($$p \approx 0.01$$) from asymmetric buffer allocation |
| **5. Symmetrized pools + A/A (v2)** | Pre-allocated pools, `V` vs. `V2` (byte-identical) vs. `I` | `V vs V2`: 16.8 ns ($$z = 8.73$$, $$p = 2.5 \times 10^{-18}$$); `V vs I`: 9.3 ns ($$z = 3.88$$) | **Bug 67:** The A/A control caught a massive address-layout / 4K-aliasing confound across separate pool addresses—invalidating any claim below ~25 ns |
| **6. Single aligned scratch buffer (v3)** | One 64-byte-aligned buffer (`memmove` outside timer), all 6 arm orders cycled | **`V vs V2` (A/A):** $$\text{AUC} = 0.50033$$, $$z = 0.76$$ ($$p = 0.447$$), low-tail $$-0.63\text{ ns}$$ ($$z = -0.41$$)<br>**`V vs I` (test):** $$\text{AUC} = 0.50041$$, $$z = 0.94$$ ($$p = 0.347$$), low-tail $$+1.17\text{ ns}$$ ($$z = +0.76$$) | **Calibrated null:** A/A collapsed from 16.8 ns ($$8.7\sigma$$) to $$-0.63\text{ ns}$$ ($$0.4\sigma$$), bounding any ML-KEM-768 implicit-rejection timing leak in OpenSSL 3.5.9 to **$$< 4.7\text{ ns/op}$$ (~10 cycles)** |

The lesson from v2 to v3 is sharp: **never trust a timing null—or a timing leak—without a passing byte-identical A/A control**. Without A/A, v2's $$z = 3.88$$ on `V vs. I` would have looked like a textbook cryptographic timing leak when it was actually smaller than the $$z = 8.73$$ cache-aliasing artifact between two identical ciphertexts. *(Open follow-up: running two distinct valid ciphertexts `V_A` vs. `V_B` on the calibrated v3 harness to rule out ciphertext-dependent timing independent of implicit rejection.)*

---

## 5. A Taxonomy of Silent Bugs—and Why Multi-Model Cross-Auditing Matters

Across 68 logged bugs, **more than 30 produced plausible, crash-free numbers** instead of exceptions. Almost all of them cluster into five recurring failure patterns:

* **Identical statistics from different inputs:** In Bugs 62, 63, and 65, swept inputs returned the exact same $$z$$-score or floor $$p$$-value—the unmistakable fingerprint of clock quantization, batch interruption, or discrete grid tie-breaking.
* **Plumbing bugs mimicking theoretical walls:** Wrong Suyama `a24` scaling (Bug 4), a 1.7-bit loose Coppersmith bound (Bug 7), swapped continued-fraction initializers in Shor (Bug 9), and an inverted SQUFOF parity check (Bug 19) all kept running and produced "method doesn't scale" curves.
* **Prose verdicts written before the run:** Three times in one session (Bugs 54–56), a script printed a hardcoded narrative conclusion directly beneath an output table that contradicted it—prompting a hard rule that verdict lines may only interpolate computed variables.
* **Unchecked power and wrong baselines:** Imbalanced classifiers scored against 0.50 (Bug 14), underpowered negatives published before computing sample power (Bugs 37, 46, 49), and a `np.object` CPU baseline that inflated a $$272\times$$ GPU speedup into $$5{,}738\times$$ (Bug 36).
* **Compensating math errors that look like theory:** In Result 87 (sieve inversion of OpenSSL's `probable_prime()`), comparing a 100-key mean of 13.49 odd steps against the *unweighted* survivor mean (8.72) and dividing by the Hardy–Littlewood twin constant ($$C_2 = 0.660165$$) yielded 13.22 and a celebrated 2.0% agreement. An adversarial review caught that `probable_prime()` samples gaps with length bias $$\mathbb{E}[G^2]/\mathbb{E}[G] = \mu(1 + \text{CV}^2)$$ (Bug 66); running the actual 20-million-odd sieve gave $$\text{CV}^2 = 0.7225 \implies \mathbf{15.04}$$ odd steps ($$14.91 \pm 0.07$$ over 20,000 length-biased draws), matching the 1024-bit data (15.20) while retiring the $$1/C_2$$ numerology.

That final bug—along with the $$8.7\sigma$$ A/A diagnosis and the single-aligned-buffer fix that collapsed it to $$z = 0.76$$—emerged directly from **cross-auditing one AI model's completed research log with a different model and forcing every dispute back onto executable code**. In Round 1, the auditor caught Bug 66 (inspection paradox) and the three Result 97 flaws—while making its own prose guess ($$\text{CV}^2 \approx 0.55 \to 13.5$$). In Round 2, running the 20M-odd simulation caught the auditor's guess (15.04) while confirming its single-buffer cache-aliasing prediction to sub-nanosecond precision.

---

## Reproducing & Extending the Lab

Every load-bearing classical and real-corpus claim in this lab is re-derived from scratch (without reading cached `.json` files) by running `py -P factor_lab_verify.py` (24/24 checks, including mandatory planted-flaw positive controls so a silent "always clean" detector cannot pass). Two lightweight checks remain open for anyone picking up the repository:

1. Run two **distinct valid ciphertexts** (`V_A` vs. `V_B`) through the calibrated v3 single-buffer ML-KEM harness (`factor_lab_mlkemcyc3.py`, where swapping in a second distinct valid ciphertext is a one-line change).
2. Add **2-byte adjacent hint swaps** to `factor_lab_mldsamall.py` to test FIPS 204's strict ascending index rule alongside unused zero-slots.

The overarching takeaway after 97 experiments is simple: in both cryptography and empirical computing, the hardest part isn't generating clever ideas—it's refusing to believe your own first green table until you've built a control sharp enough to break it.
