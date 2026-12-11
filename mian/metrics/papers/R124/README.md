# A Systematic Reed-Solomon Encoder with Arbitrary Parity Positions

[PDF](../../../references/RS/R124-2009.pdf) · SHA-256 f4653e2ce3a25656fef463d9d45a584f1c3aa9d84bfc3c2fc7e45a68e38e4ea9

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

Reed–Solomon (RS) codes are used for forward error cor- rection in a wide range of applications, ranging from storage systems over digital communications to deep-space explo- ration. In general, in a RS code of length n and dimension k, deﬁned over a ﬁnite ﬁeld IF2m, a codeword of length n symbols is encoded from k data symbols, consisting of m bits per symbol. Due to the linearity of RS codes, encoding can be done systematically, i.e., a block of 2t = n −k parity symbols is simply pre– or appended to the unaltered block of k data symbols. The advantage of this technique is that after error correction, the receiver can easily extract the data symbols from the codeword without any post-processing. Furthermore, very efﬁcient hardware implementations using basic shift register circuits are available for such systematic Reed–Solomon encoders. In the current working draft \[1\] of the upcoming ATSC Mobile/Handheld Digital Television Standard (ATSC–M/H), a systematic t = 10-error-correcting Reed–Solomon code of length n = 207 bytes and dimension k = n −2t = 187 bytes, deﬁned over the ﬁnite ﬁeld IF256, is intended for forward error correction. Due to backward compatibility requirements to already deployed legacy ATSC receivers, a RS encoder for the new ATSC–M/H standard must be able to produce different encoding mappings depending on the type of ATSC data to be transmitted. In an ATSC legacy mode, the so-called main service data packets of size k bytes shall be encoded to regular systematic Reed–Solomon codewords by adding 2t = 20 parity bytes to the end of each packet, i.e., 

### PDF 第 1 页

This can easily be done with regular systematic RS encoders in form of simple shift register circuits as depicted in Fig. 1, which are widely available today. Due to the chosen ﬁeld IF256 = IF28 with m = 8, symbols are equal to bytes. For data packets belonging to new ATSC–M/H services, a more advanced transmission system is deﬁned in the ATSC– M/H working draft. In particular, a different Reed–Solomon encoding is to be performed during the post-processing stage of this system. As described in Section 5.3.2.9 and Table A.1 of \[1\], the 2t RS parity bytes are supposed to be inserted at predeﬁned positions within the codewords, for example 

### PDF 第 1 页

In order for these codewords to be correctly decoded by RS decoders in legacy receivers, they must be valid RS codewords according to the original deﬁnition in the ATSC standard. Generating ˜cRS by a simple re-ordering of cRS would produce illegal codewords and result in decoding errors at legacy receivers. Hence, a modiﬁed Reed–Solomon encoder must be used to explicitly produce such codewords. Because the unaltered data bytes Iℓ, ℓ= 0, . . . , k −1, are still visible within the codewords ˜cRS, this code can be referred to as a systematic code. In this report, a Reed–Solomon encoder which efﬁciently produces codewords with arbitrary parity positions according to any predeﬁned pattern is derived and designed. We start with a general description of systematic Reed–Solomon codes in Section 2, followed by the derivation of the parity-check matrix of a systematic RS code with arbitrary parity positions in Section 3. In the last Section 4, we ﬁnd an expression to calculate the actual parity symbols and present an efﬁcient hardware design of an encoder for such a code. 

### PDF 第 2 页

and elements Of finite field Fq, where is the size ln order t0 find an expression for the parity symbols 尸 of

### PDF 第 2 页

and dlmension the field be defined _ 1 within a codeword, e.g.

### PDF 第 2 页

are consecuuve Of the primltive element a of IFq and H = （ 8 ）

### PDF 第 2 页

be expressed in terms Of 7 / and some matrix 月

### PDF 第 2 页

7 尸 PI （ 4 ） the storage requirement for H on the one hand and the

### PDF 第 2 页

Combimng Equations （ 2 ） and （ 4 ） a systematic parity-check

### PDF 第 2 页

and a Vandermonde vector 丛 consisting Of 2t consecutive

### PDF 第 2 页

Of degree 一 1 and coefficient vector with the element

### PDF 第 2 页

llsys = 月 H, and hence 尸 = BJt 」 （ 6 ）

### PDF 第 2 页

Vandermonde matrix is 0f full rank and nonsmgular (see page 201 ）

### PDF 第 2 页

29 in \[ 2 \] ） Consequently, 月 will be nonsingular and its

### PDF 第 3 页

the inner product 0f the 丿 -th row of H and the codeword 0

### PDF 第 3 页

will be called “ ． 0 / oc 0 and the polynomal (@) 讠 0

### PDF 第 4 页

In summary, from Eq. (24), the following terms are required to calculate the parity symbols Pj: 1) the data vector I with zero-padded parity positions ij, 2) the term (1 −x)−1 for nonzero values of x ∈IFq\{0}, 3) the term Λ′(x)−1, evaluated at x = αij, j = 0, . . . , 2t−1, and 4) the term Λ(x)x−1, evaluated at x = αℓ, ℓ= 0, . . . , n −1. 

### PDF 第 4 页

The values of the term (1−x)−1, for x ∈IFq, can be computed ahead of time and stored in a sequence of memory elements, for example a shift register. Because each parity symbol Pj evaluates this term at a different element x = αij−ℓ, all memory elements of such a shift register must be accessible at all times. Also, due to the arbitrary parity positions ij, the sequence  αij−ℓ , ℓ= 0, . . . , n −1, may take on any of the q −1 nonzero values of IFq, thus the shift register must be of size q −1. Additionally, the register containing the element with exponent 0, i.e. (1 −α0)−1, must be set to 0 to prevent numerical instability and avoid additional logic switches. The next step is to do an efﬁcient evaluation of the terms Λ′(x)−1 at x = αij, j = 0, . . . , 2t −1 and Λ(x)x−1 at x = αℓ, ℓ= 0, . . . , n −1. For ﬁnite ﬁelds IFq with the restriction of the size q = 2m, a comparison of the expressions for 

### PDF 第 4 页

for i = 0, . . . , t −1. Thus, the evaluation of the term Λ′(x) is a byproduct of the evaluation of Λ(x)x−1. The value of Λ′(x) is then simply inverted to get Λ′(x)−1. A very efﬁcient architecture for simultaneously evaluating Λ′(x) and Λ(x)x−1 

### PDF 第 4 页

is a combined Chien search \[4\] circuit as shown in Fig. 3. If the memory elements are initialized with the coefﬁcients λ0, . . . , λ2t, this circuit will output the values of Λ′(αℓ) and Λ(αℓ)α−ℓwith each clock cycle ℓ= 0, . . . , n −1. 

### PDF 第 4 页

Fig. 3. Chien search circuit simultaneously evaluating Λ′(x) and Λ(x) 

### PDF 第 4 页

Input: Data vector I with zero-padded parity positions ij Required: Values (1−αij−ℓ)−1 for all (ij −ℓ) = 0, . . . , q−2 Required: Chien search evaluation for Λ(x)x−1 and Λ′(x)−1 

### PDF 第 4 页

\[1\] ATSC–M/H Standard, Part 2 – RF/Transmission System Characteristics (A/153, Part 2:2009), Advanced Television Systems Committee W.D., Rev. 13, Mar. 2009. \[2\] R. Horn and C. Johnson, Matrix Analysis. Cambridge Univ. Press, 1985. \[3\] F. D. Parker, “Inverses of Vandermonde Matrices,” The American Math- ematical Monthly, vol. 71, pp. 410–411, Apr. 1964. \[4\] R. Chien, “Cyclic Decoding Procedures for Bose–Chaudhuri– Hocquenghem Codes,” IEEE Transactions on Information Theory, vol. 10, no. 4, pp. 357–363, Oct. 1964. 

