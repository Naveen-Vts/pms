package com.vts.pfms.print.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Entity
@Table(name = "project_expenditure_head")
public class ProjectExpenditureHead {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "expenditure_head_id")
	private Long expenditureHeadId;

	@Column(name = "project_id")
	private Long projectId;

	@Column(name = "minor_head")
	private String minorHead;

	@Column(name = "head_name")
	private String headName;

	@Column(name = "row_order")
	private Integer rowOrder;

	@Column(name = "sanctioned", precision = 15, scale = 2)
	private BigDecimal sanctioned;

	@Column(name = "expenditure", precision = 15, scale = 2)
	private BigDecimal expenditure;

	@Column(name = "commitment", precision = 15, scale = 2)
	private BigDecimal commitment;

	@Column(name = "in_pipeline", precision = 15, scale = 2)
	private BigDecimal inPipeline;

	@Column(name = "balance", precision = 15, scale = 2)
	private BigDecimal balance;

	@Column(name = "file_name")
	private String fileName;

	@Column(name = "created_by")
	private String createdBy;

	@Column(name = "created_date")
	private LocalDateTime createdDate;

	@Column(name = "modified_by")
	private String modifiedBy;

	@Column(name = "modified_date")
	private LocalDateTime modifiedDate;

	@Column(name = "is_active")
	private Integer isActive;
}
